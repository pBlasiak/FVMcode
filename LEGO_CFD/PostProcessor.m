classdef PostProcessor
    % POSTPROCESSOR Klasa narzędziowa do wizualizacji i weryfikacji wyników FVM 1D
    
    methods (Static)
        function [x_full, val_full] = getFullProfile(field, lambda)
            % Rekonstruuje pełny profil wraz z wartościami na ściankach x=0 i x=L
            if nargin < 2
                lambda = 1; % Domyślne k do ekstrapolacji przy warunku Neumanna
            end
            mesh = field.mesh;
            
            % Lewy brzeg (West)
            if strcmpi(field.bcWest.type, 'Dirichlet')
                val_W = field.bcWest.value;
            else % Neumann: q_in = -k * (T_P1 - T_W) / dx_WP(1)
                val_W = field.values(1) + field.bcWest.value * mesh.dx_WP(1) / lambda;
            end
            
            % Prawy brzeg (East)
            if strcmpi(field.bcEast.type, 'Dirichlet')
                val_E = field.bcEast.value;
            else % Neumann: q_in = -k * (T_PN - T_E) / dx_PE(end)
                val_E = field.values(end) + field.bcEast.value * mesh.dx_PE(end) / lambda;
            end
            
            x_full   = [0, mesh.x_P, mesh.L];
            val_full = [val_W, field.values, val_E];
        end
        
        function plot(field, lambda)
            % Rysuje czysty, gotowy do prezentacji wykres pojedynczego pola
            if nargin < 2, lambda = 1; end
            [x_full, val_full] = PostProcessor.getFullProfile(field, lambda);
            
            figure('Color', 'w', 'Position', [200, 200, 800, 450]);
            plot(x_full, val_full, '-o', 'LineWidth', 1.8, 'MarkerSize', 6, ...
                 'MarkerFaceColor', [0.2, 0.5, 0.8], 'Color', [0.1, 0.3, 0.6]);
            grid on;
            xlabel('Położenie x [m]', 'FontSize', 11, 'FontWeight', 'bold');
            ylabel(field.name, 'FontSize', 11, 'FontWeight', 'bold');
            title(sprintf('Rozkład: %s (Nx = %d)', field.name, field.mesh.Nx), 'FontSize', 13);
        end
        
        function compare(fields, labels, lambda)
            % Porównuje wiele obiektów Field na jednym wykresie (np. różne siatki lub iteracje)
            if nargin < 3, lambda = 1; end
            figure('Color', 'w', 'Position', [200, 200, 850, 480]);
            hold on; grid on;
            colors = lines(numel(fields));
            
            for idx = 1:numel(fields)
                [x_f, v_f] = PostProcessor.getFullProfile(fields{idx}, lambda);
                plot(x_f, v_f, '-o', 'LineWidth', 1.5, 'MarkerSize', 5, ...
                     'Color', colors(idx,:), 'DisplayName', labels{idx});
            end
            
            xlabel('Położenie x [m]', 'FontSize', 11, 'FontWeight', 'bold');
            ylabel(fields{1}.name, 'FontSize', 11, 'FontWeight', 'bold');
            title('Porównanie wyników FVM', 'FontSize', 13);
            legend('Location', 'best');
        end
        
        function compareAnalytical(field, exactFunc, lambda)
            % Porównuje wynik FVM z funkcją analityczną @(x) i liczy błąd L2
            if nargin < 3, lambda = 1; end
            [x_full, val_full] = PostProcessor.getFullProfile(field, lambda);
            x_dense = linspace(0, field.mesh.L, 300);
            
            figure('Color', 'w', 'Position', [200, 200, 850, 480]);
            plot(x_dense, exactFunc(x_dense), 'k-', 'LineWidth', 1.8, 'DisplayName', 'Rozwiązanie analityczne');
            hold on; grid on;
            plot(x_full, val_full, 'ro', 'MarkerSize', 7, 'MarkerFaceColor', 'r', 'DisplayName', 'FVM (węzły + brzegi)');
            
            % Błąd w środkach komórek
            err = abs(field.values - exactFunc(field.mesh.x_P));
            fprintf('--- Weryfikacja z rozwiązaniem analitycznym ---\n');
            fprintf('Maksymalny błąd w węzłach: %.4e\n', max(err));
            fprintf('Średni błąd L2:            %.4e\n', sqrt(mean(err.^2)));
            
            xlabel('Położenie x [m]', 'FontSize', 11, 'FontWeight', 'bold');
            ylabel(field.name, 'FontSize', 11, 'FontWeight', 'bold');
            title(sprintf('FVM vs Analityczne (Nx = %d)', field.mesh.Nx), 'FontSize', 13);
            legend('Location', 'best');
        end
        
        function plotIterationHistory(x_plot, historyMatrix, iterLabels)
            % Rysuje historię zbieżności iteracyjnej (np. do pokazu linearyzacji)
            figure('Color', 'w', 'Position', [200, 200, 900, 480]);
            hold on; grid on;
            nIter = size(historyMatrix, 1);
            colors = lines(nIter);
            
            for idx = 1:nIter
                style = '-o';
                if idx == 1, style = 'k--'; end
                plot(x_plot, historyMatrix(idx, :), style, 'Color', colors(idx,:), ...
                     'LineWidth', 1.3, 'MarkerSize', 4, 'DisplayName', iterLabels{idx});
            end
            xlabel('Położenie x [m]', 'FontSize', 11, 'FontWeight', 'bold');
            ylabel('Temperatura [K]', 'FontSize', 11, 'FontWeight', 'bold');
            title('Przebieg iteracji nieliniowych', 'FontSize', 13);
            legend('Location', 'bestoutside');
        end
    end
end