classdef Field < handle
    properties
        mesh        % Obiekt klasy Mesh
        name        % Nazwa zmiennej (np. 'T', 'phi')
        values      % Wektor wartości w węzłach P: 1 x Nx
        bcWest      % Struktura warunku brzegowego zachodniego
        bcEast      % Struktura warunku brzegowego wschodniego
    end

    methods
        function obj = Field(mesh, initialVal, name)
            obj.mesh = mesh;
            obj.values = ones(1, mesh.Nx) * initialVal;
            if nargin > 2
                obj.name = name;
            else
                obj.name = 'phi';
            end

            % Domyślne warunki brzegowe (Dirichlet = 0)
            obj.bcWest = struct('type', 'Dirichlet', 'value', 0);
            obj.bcEast = struct('type', 'Dirichlet', 'value', 0);
        end

        function obj = setBC(obj, boundary, type, value)
            if ~strcmpi(type, 'Dirichlet') && ~strcmpi(type, 'Neumann')
                error('Nieznany typ warunku brzegowego. Użyj ''Dirichlet'' lub ''Neumann''.');
            end

            if strcmpi(boundary, 'West') || strcmpi(boundary, 'W')
                obj.bcWest = struct('type', type, 'value', value);
            elseif strcmpi(boundary, 'East') || strcmpi(boundary, 'E')
                obj.bcEast = struct('type', type, 'value', value);
            else
                error('Nieznana krawędź. Użyj ''West'' lub ''East''.');
            end
        end
    end
end