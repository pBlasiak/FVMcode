classdef Solver
    methods (Static)
        function phi = solveTDMA(eqSys)
            % Algorytm TDMA (Tridiagonal Matrix Algorithm) z książki Patankara
            % Rozwiązuje równanie: a_P * phi_P = a_E * phi_E + a_W * phi_W + b

            Nx = eqSys.Nx;
            aP = eqSys.aP;
            aE = eqSys.aE;
            aW = eqSys.aW;
            b  = eqSys.b;

            P = zeros(1, Nx);
            Q = zeros(1, Nx);
            phi = zeros(1, Nx);

            % Przebieg w przód (Forward Elimination)
            P(1) = aE(1) / aP(1);
            Q(1) = b(1) / aP(1);

            for i = 2:Nx
                denom = aP(i) - aW(i) * P(i-1);
                P(i) = aE(i) / denom;
                Q(i) = (b(i) + aW(i) * Q(i-1)) / denom;
            end

            % Przebieg w tył (Backward Substitution)
            phi(Nx) = Q(Nx);
            for i = Nx-1:-1:1
                phi(i) = P(i) * phi(i+1) + Q(i);
            end
        end

        function phi = solveDirect(eqSys)
            % Rozwiązanie bezpośrednie za pomocą operatora mldivide (\)
            [A, B] = eqSys.toMatrix();
            phi = (A \ B)';
        end

        function err = checkConvergence(T_new, T_old, iter)
            % Oblicza maksymalną zmianę między iteracjami i wypisuje postęp.
            % T     - obiekt klasy Field
            % T_old - wektor wartości z poprzedniej iteracji (T_old = T.values)
            % iter  - numer bieżącej iteracji

            err = max(abs(T_new - T_old));
            fprintf('Iteracja %2d: błąd = %.3e K, min(T) = %10.2f K\n', ...
                iter, err, min(T_new));
        end
    end
end