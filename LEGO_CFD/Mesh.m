classdef Mesh
    properties
        L       % Długość domeny obliczeniowej [m]
        Nx      % Liczba objętości kontrolnych (komórek)
        A       % Pole przekroju poprzecznego [m^2]
        dx      % Szerokość komórki dx [m]
        dV      % Objętość komórki dV = A * dx [m^3]
        x_f     % Współrzędne ścianek komórek (faces): 1 x (Nx + 1)
        x_P     % Współrzędne środków komórek (nodes P): 1 x Nx
        dx_PE   % Odległości między węzłem P a sąsiadem E [m]
        dx_WP   % Odległości między węzłem P a sąsiadem W [m]
    end

    methods
        function obj = Mesh(L, Nx, A)
            if nargin < 3
                A = 1.0; % Domyślne jednostkowe pole przekroju [m^2]
            end
            obj.L = L;
            obj.Nx = Nx;
            obj.A = A;
            obj.dx = L / Nx;
            obj.dV = A * obj.dx;

            % Współrzędne ścianek (od 0 do L)
            obj.x_f = linspace(0, L, Nx + 1);

            % Współrzędne środków komórek P
            obj.x_P = obj.x_f(1:end-1) + obj.dx / 2;

            % Domyślne odległości między węzłami wewnętrznymi
            obj.dx_PE = obj.dx * ones(1, Nx);
            obj.dx_WP = obj.dx * ones(1, Nx);

            % Odległości na brzegach (od węzła skrajnego do ściany domeny)
            obj.dx_WP(1) = obj.dx / 2;
            obj.dx_PE(end) = obj.dx / 2;
        end
    end
end