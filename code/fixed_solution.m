function fixed_solution()

        % Define the float solution for ambiguities N1 and N2
        N1_hat = 5.3; % Float solution for N1
        N2_hat = 3.4; % Float solution for N2
        N_hat = [N1_hat; N2_hat]; % Combine into a column vector
        
        % Compute the integer ambiguities using the rounded method
        N_breve = round(N_hat) % Round each element to the nearest integer
        
        % Variance-Covariance Matrix (VCM) of unsolved ambiguities (N1 and N2)
        Q_NN_hat = [2.52 2.73; 
                    2.73 4.01]; % In appropriate units
        
        % Cofactor matrix between ambiguities and coordinates (in mm)
        Q_Nx_hat = [7.5 16.5 25.5; 
                    12   9.5 20.5]; 
        
        % Cofactor matrix between coordinates and ambiguities (transpose of Q_Nx_hat)
        Q_xN_hat = Q_Nx_hat'; 
        
        % Variance-Covariance Matrix (VCM) of estimated coordinates (in mm^2)
        Q_xx_hat = [200 150 50; 
                    150 250 75; 
                    50  75  400]; 
        
        % Compute the change in coordinates (dx) due to the correction from float to fixed solution
        % Formula: dx = -Q_xN_hat * inv(Q_NN_hat) * (N_hat - N_breve)
        dx = -1 * (Q_xN_hat * inv(Q_NN_hat) * (N_hat - N_breve));
        
        % Display the computed change in coordinates
        disp('Change in Coordinates (dx):');
        disp(dx);
        
        % Compute the updated VCM of the fixed solution for coordinates
        % Formula: Q_xx_breve = Q_xx_hat - (Q_xN_hat * inv(Q_NN_hat) * Q_Nx_hat)
        Q_xx_breve = Q_xx_hat - (Q_xN_hat * inv(Q_NN_hat) * Q_Nx_hat);
        
        % Display the updated VCM for the fixed solution
        disp('New Variance-Covariance Matrix (Q_(x̆x̆)):' );
        disp(Q_xx_breve);

end