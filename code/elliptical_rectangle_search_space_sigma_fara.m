function elliptical_rectangle_search_space_sigma_fara()

    % Given values
    N_hat = [5.3; 3.4]; % Float solution for ambiguities (non-integer values)
    Q_NN_hat = [2.52, 2.73; 2.73, 4.01]; % Variance-covariance matrix for the ambiguities
    chi_square_value = 2.5; % Chi-square threshold defining the confidence region

    % Compute standard deviations and correlations from Q_NN_hat
    sigma = sqrt(diag(Q_NN_hat)); % Standard deviations for N1 and N2
    correlation = Q_NN_hat(1, 2) / (sigma(1) * sigma(2)); % Correlation coefficient

    % Ellipse parameters derived from variance-covariance matrix
    [V, D] = eig(Q_NN_hat); % Eigen decomposition of Q_NN_hat

    % Generate points for the confidence ellipse
    ellipse_points = V * sqrt(chi_square_value * D) * ...
                     [cos(linspace(0, 2*pi, 100)); sin(linspace(0, 2*pi, 100))];

    % Define the rectangular search space bounds, ensuring it just touches the ellipse
    N1_rect_min = N_hat(1) + min(ellipse_points(1, :));
    N1_rect_max = N_hat(1) + max(ellipse_points(1, :));
    N2_rect_min = N_hat(2) + min(ellipse_points(2, :));
    N2_rect_max = N_hat(2) + max(ellipse_points(2, :));

    % Generate integer search ranges based on the adjusted bounding box
    N1_range = floor(N1_rect_min):ceil(N1_rect_max);
    N2_range = floor(N2_rect_min):ceil(N2_rect_max);

    % Plot the confidence ellipse
    figure;
    plot(N_hat(1) + ellipse_points(1, :), N_hat(2) + ellipse_points(2, :), ...
        'r', 'LineWidth', 2, 'DisplayName', 'Confidence Ellipse');
    hold on;

    % Plot the rectangle search space
    rectangle('Position', [N1_rect_min, N2_rect_min, ...
        N1_rect_max - N1_rect_min, N2_rect_max - N2_rect_min], ...
        'EdgeColor', 'k', 'LineWidth', 1.5, 'LineStyle', '-');
    % Manually add the rectangle to the legend
    plot(NaN, NaN, 'k-', 'LineWidth', 1.5, 'DisplayName', 'Rectangular Search Space');

    % Initialize arrays for ellipse candidates, rectangle-only candidates, and their compatibility scores
    ellipse_candidates = [];
    rectangle_candidates = [];
    compatibility_scores = [];
    rectangle_compatibility_scores = []; % For compatibility scores outside the ellipse

    % Iterate through the search range for N1 and N2
    for N1 = N1_range
        for N2 = N2_range
            % Compute the deviation (delta_N) from the float solution
            delta_N = [N1; N2] - N_hat;

            % Calculate the chi-square value for the candidate point
            Omega = delta_N' * (Q_NN_hat \ delta_N); % Efficient computation of chi-square

            % Check if the point satisfies the chi-square threshold (ellipse condition)
            if Omega <= chi_square_value
                % Compatibility test based on correlation
                compatibility = 1 - correlation^2;
                compatibility_score = compatibility * exp(-0.5 * Omega); % Gaussian weighting

                % Store the candidate and its compatibility score
                ellipse_candidates = [ellipse_candidates; N1, N2]; 
                compatibility_scores = [compatibility_scores; compatibility_score];
            elseif (N1 >= N1_rect_min && N1 <= N1_rect_max) && ...
                   (N2 >= N2_rect_min && N2 <= N2_rect_max)
                % Points not in the ellipse but within the rectangle
                rectangle_candidates = [rectangle_candidates; N1, N2];
                compatibility = 1 - correlation^2;
                rectangle_compatibility_scores = [rectangle_compatibility_scores; compatibility * exp(-0.5 * Omega)];
            end
        end
    end

    % Combine all candidates and their compatibility scores
    all_candidates = [ellipse_candidates; rectangle_candidates];
    all_scores = [compatibility_scores; rectangle_compatibility_scores];

    % Plot all candidates with a single consistent colormap
    if ~isempty(all_candidates)
        scatter(all_candidates(:, 1), all_candidates(:, 2), 50, all_scores, 'filled', ...
            'DisplayName', 'Candidates (Weighted by Compatibility)');
        colormap(gca, 'parula'); % Use the consistent colormap (parula)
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
    title('Elliptical and Rectangle Search Space (Sigma/FARA method) for Integer Ambiguity Candidates', 'FontSize', 16); % Title
    legend('FontSize', 12, 'Location', 'best'); % Add legend
    grid on; % Add grid

    % Display results
    disp(['Number of candidates within the ellipse: ', num2str(size(ellipse_candidates, 1))]);
    disp(['Number of candidates within the rectangle (but outside the ellipse): ', ...
        num2str(size(rectangle_candidates, 1))]);

    hold off;
end
