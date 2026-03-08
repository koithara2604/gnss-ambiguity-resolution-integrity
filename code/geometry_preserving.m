function geometry_preserving()

    % Define the range of values for alpha and beta
    alpha = -100:1:100;
    beta = -100:1:100;
    
    % Length of alpha and beta ranges
    n_alpha = length(alpha);
    n_beta = length(beta);
    
    % Frequencies f1 and f2 in Hz
    f1 = 2 * 77 * 10.23e6;  
    f2 = 2 * 60 * 10.23e6;
    
    % Predefine arrays for ionospheric refraction (I_1,2) and wavelength (λ_1,2)
    I_12 = zeros(n_alpha, n_beta);
    lambda_12 = zeros(n_alpha, n_beta);
    
    % Speed of light (c) in m/s
    c = 299792458;
    
    % Vectorize computation of I_12 and lamda_12
    [alpha_grid, beta_grid] = meshgrid(alpha, beta); % Create grids for alpha and beta
    
    % Compute ionospheric refraction I_12
    I_12 = ((alpha_grid * f1 * f2) + (beta_grid * f1^2)) ./ ...
           (f2 * (alpha_grid * f1 + beta_grid * f2));
    
    % Compute wavelength lamda_12
    lambda_12 = c ./ (alpha_grid * f1 + beta_grid * f2);
    
    % Clamp values of I_12 to [0, 1]
    I_12 = max(0, min(1, I_12));
    
    % Clamp values of lamda_12 to [0, 1]
    lambda_12 = max(0, min(1, lambda_12));
    
    % Plot I_1,2
    figure;
    mesh(alpha, beta, I_12);
    xlabel('Alpha (\alpha)', 'FontSize', 12);
    ylabel('Beta (\beta)', 'FontSize', 12);
    zlabel('Ion\_ref', 'FontSize', 12);
    title('Ionospheric Refraction (I_{1,2}) Over \alpha and \beta Ranges', 'FontSize', 14);
    colorbar;
    c = colorbar;
    c.Label.String = 'Ionosphere';
    c.Label.FontSize = 12;
    caxis([0, 1]);  % Set color axis range
    colormap('jet');
    
    % Plot λ_1,2
    figure;
    mesh(alpha, beta, lambda_12);
    xlabel('Alpha (\alpha)', 'FontSize', 12);
    ylabel('Beta (\beta)', 'FontSize', 12);
    zlabel('\lambda', 'FontSize', 12);
    title('Wavelength (\lambda_{1,2}) Over \alpha and \beta Ranges', 'FontSize', 14);
    colorbar;
    c = colorbar;
    c.Label.String = 'Wavelength (m)';
    c.Label.FontSize = 12;
    caxis([0, 1]);  % Set color axis range
    colormap('jet');

end