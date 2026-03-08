function elliptical_rectangle_search_space_rounded_method()

    % Given values
    N_hat = [5.3; 3.4]; % Float solution for ambiguities (non-integer values)
    Q_NN_hat = [2.52, 2.73; 2.73, 3.44]; % Variance-covariance matrix for the ambiguities
    chi_square_value = 2.5; % Chi-square threshold defining the confidence region

    % Ellipse parameters derived from variance-covariance matrix
    [V, D] = eig(Q_NN_hat); % V: eigenvectors, D: eigenvalues

    % Generate points for the ellipse
    ellipse_points = V * sqrt(chi_square_value * D) * ...
                     [cos(linspace(0, 2*pi, 100)); sin(linspace(0, 2*pi, 100))];

    % Adjust the bounding box of the ellipse for exact contact with the rectangle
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

    % Plot the rectangle in black solid line (just touching the ellipse)
    rectangle('Position', [N1_rect_min, N2_rect_min, ...
        N1_rect_max - N1_rect_min, N2_rect_max - N2_rect_min], ...
        'EdgeColor', 'k', 'LineWidth', 1.5, 'LineStyle', '-');
    % Manually add the rectangle to the legend
    plot(NaN, NaN, 'k-', 'LineWidth', 1.5, 'DisplayName', 'Rectangular Search Space');

    % Initialize arrays to store all candidates
    all_candidates = [];

    % Iterate through the search range for N1 and N2
    for N1 = N1_range
        for N2 = N2_range
            % Compute the deviation (delta_N) from the float solution
            delta_N = [N1; N2] - N_hat;

            % Calculate the chi-square value for the candidate point
            Omega = delta_N' * (Q_NN_hat \ delta_N);

            % Store all valid candidates (inside rectangle)
            if (N1 >= N1_rect_min && N1 <= N1_rect_max) && ...
               (N2 >= N2_rect_min && N2 <= N2_rect_max)
                all_candidates = [all_candidates; N1, N2]; %#ok<AGROW>
            end
        end
    end

    % Plot all valid integer ambiguity candidates with the same color
    if ~isempty(all_candidates)
        plot(all_candidates(:, 1), all_candidates(:, 2), 'bx', 'MarkerSize', 8, ...
            'DisplayName', 'Valid Candidates'); % All valid candidates
    end

    % Highlight the float solution
    plot(N_hat(1), N_hat(2), 'ro', 'MarkerSize', 8, 'LineWidth', 2, ...
        'DisplayName', 'Float Solution');

    % Annotate the plot
    xlabel('N1', 'FontSize', 14); % Label for the x-axis
    ylabel('N2', 'FontSize', 14); % Label for the y-axis
    title('Elliptical-Rectangle Search Space (Rounded method) for Integer Ambiguity Candidates', 'FontSize', 16); % Title
    legend('FontSize', 12, 'Location', 'best'); % Add legend with appropriate font size
    grid on; % Add grid

    % Display the total number of valid candidates
    disp(['Number of valid candidates within the rectangle: ', num2str(size(all_candidates, 1))]);

    hold off;
end
