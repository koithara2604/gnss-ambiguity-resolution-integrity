function elliptical_search_space_sigma_fara()

    % Given values
    N_hat = [5.3; 3.4]; % Float solution for ambiguities (non-integer values)
    Q_NN_hat = [2.52, 2.73; 2.73, 4.01]; % Variance-covariance matrix for the ambiguities
    chi_square_value = 2.5; % Chi-square threshold defining the confidence region

    % Compute standard deviations and correlations from Q_NN_hat
    sigma = sqrt(diag(Q_NN_hat)); % Standard deviations for N1 and N2
    correlation = Q_NN_hat(1, 2) / (sigma(1) * sigma(2)); % Correlation coefficient
    
    % Define the component-wise search range based on 3-sigma bounds
    search_radius = 3 * sigma; % Maximum search radius for each component
    N1_range = floor(N_hat(1) - search_radius(1)):ceil(N_hat(1) + search_radius(1));
    N2_range = floor(N_hat(2) - search_radius(2)):ceil(N_hat(2) + search_radius(2));

    % Ellipse parameters derived from variance-covariance matrix
    [V, D] = eig(Q_NN_hat); % Eigen decomposition of Q_NN_hat

    % Generate points for the confidence ellipse
    ellipse_points = V * sqrt(chi_square_value * D) * [cos(linspace(0, 2*pi, 100)); sin(linspace(0, 2*pi, 100))];

    % Plot the confidence ellipse
    figure;
    plot(N_hat(1) + ellipse_points(1, :), N_hat(2) + ellipse_points(2, :), 'r', 'LineWidth', 2, 'DisplayName', 'Confidence Ellipse');
    hold on;

    % Initialize arrays for candidates and compatibility results
    candidates = [];
    compatibility_scores = [];

    % Iterate through the component-wise search range for N1 and N2
    for N1 = N1_range
        for N2 = N2_range
            % Compute the deviation (delta_N) from the float solution
            delta_N = [N1; N2] - N_hat;

            % Calculate the chi-square value for the candidate point
            Omega = delta_N' * (Q_NN_hat \ delta_N); % Efficient computation of chi-square

            % Check if the point satisfies the chi-square threshold
            if Omega <= chi_square_value
                % Compatibility test based on correlation
                compatibility = 1 - correlation^2;
                compatibility_score = compatibility * exp(-0.5 * Omega); % Gaussian weighting

                % Store the candidate and its compatibility score
                candidates = [candidates; N1, N2]; 
                compatibility_scores = [compatibility_scores; compatibility_score]; 
            end
        end
    end

    % Plot valid integer ambiguity candidates
    if ~isempty(candidates)
        scatter(candidates(:, 1), candidates(:, 2), 50, compatibility_scores, 'filled', 'DisplayName', 'Valid Candidates (Weighted by Compatibility)');
       
        c = colorbar; % Show compatibility scale
        c.Label.String = 'Compatibility Score'; % Label the color bar
        c.FontSize = 12; % Set font size for color bar label
    end

    % Highlight the float solution
    plot(N_hat(1), N_hat(2), 'ro', 'MarkerSize', 8, 'LineWidth', 2, ...
        'DisplayName', 'Float Solution');

    % Annotate the plot
    xlabel('N1', 'FontSize', 14); % Label for the x-axis
    ylabel('N2', 'FontSize', 14); % Label for the y-axis
    title('Elliptical Search Space (Sigma/FARA method) for Integer Ambiguity Candidates', 'FontSize', 16); % Title
    legend('FontSize', 12, 'Location', 'best'); % Add legend
    grid on; % Add grid

    % Display results
    disp(['Number of valid candidates: ', num2str(size(candidates, 1))]);
    disp('Candidates and their compatibility scores:');
    disp(table(candidates(:, 1), candidates(:, 2), compatibility_scores, 'VariableNames', {'N1', 'N2', 'CompatibilityScore'}));

    hold off;
end
