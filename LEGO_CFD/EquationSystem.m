classdef EquationSystem
    properties
        Nx      % Liczba równań
        aP      % Współczynnik dla węzła głównego P
        aE      % Współczynnik dla sąsiada wschodniego E
        aW      % Współczynnik dla sąsiada zachodniego W
        b       % Wyraz wolny (źródło + warunki brzegowe)
    end

    methods
        function obj = EquationSystem(Nx)
            obj.Nx = Nx;
            obj.aP = zeros(1, Nx);
            obj.aE = zeros(1, Nx);
            obj.aW = zeros(1, Nx);
            obj.b  = zeros(1, Nx);
        end

        % funkcja tylko do celów wizualizacji macierzy A i wektora b
        function [macierzA, wektorB] = toMatrix(obj)
            % Konwersja z zapisu Patankara na pełną macierz A * phi = B
            macierzA = zeros(obj.Nx, obj.Nx);
            wektorB = obj.b(:);

            for i = 1:obj.Nx
                macierzA(i, i) = obj.aP(i);
                if i > 1
                    macierzA(i, i-1) = -obj.aW(i);
                end
                if i < obj.Nx
                    macierzA(i, i+1) = -obj.aE(i);
                end
            end
        end
    end
end