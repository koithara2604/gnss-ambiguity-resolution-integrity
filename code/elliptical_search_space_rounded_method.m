function elliptical_search_space_rounded_method()

    % Given values
    N_hat = [5.3; 3.4]; % Float solution for ambiguities (non-integer values)
    Q_NN_hat = [2.52, 2.73; 2.73, 4.01]; % Variance-covariance matrix for the ambiguities
    chi_square_value = 2.5; % Chi-square threshold defining the confidence region

    % Define the search range for integer candidates
    search_radius = 15; % Maximum distance from the float solution to search for candidates
    N1_range = floor(N_hat(1) - search_radius):ceil(N_hat(1) + search_radius); % Range for N1 around the float solution
    N2_range = floor(N_hat(2) - search_radius):ceil(N_hat(2) + search_radius); % Range for N2 around the float solution

    % Ellipse parameters derived from variance-covariance matrix
    % Eigenvalue decomposition of Q_NN_hat
    [V, D] = eig(Q_NN_hat); % V: eigenvectors, D: eigenvalues

    % Generate points for the ellipse
    ellipse_points = V * sqrt(chi_square_value * D) * ...
                     [cos(linspace(0, 2*pi, 100)); sin(linspace(0, 2*pi, 100))];

    % Plot the confidence ellipse
    figure;
    plot(N_hat(1) + ellipse_points(1, :), N_hat(2) + ellipse_points(2, :), ...
        'r', 'LineWidth', 2, 'DisplayName', 'Confidence Ellipse');
    hold on;

    % Initialize an array to store integer ambiguity candidates
    candidates = [];

    % Iterate through the search range for N1 and N2
    for N1 = N1_range
        for N2 = N2_range
            % Compute the deviation (delta_N) from the float solution
            delta_N = [N1; N2] - N_hat;

            % Calculate the chi-square value for the candidate point
            Omega = delta_N' * (Q_NN_hat \ delta_N); % Efficient form using matrix division

            % Check if the point satisfies the chi-square threshold
            if Omega <= chi_square_value
                % Store the candidate if valid
                candidates = [candidates; N1, N2]; %#ok<AGROW>
            end
        end
    end

    % Plot valid integer ambiguity candidates
    if ~isempty(candidates)
        plot(candidates(:, 1), candidates(:, 2), 'bx', 'MarkerSize', 8, ...
            'DisplayName', 'Valid Candidates'); % Valid candidates
    end

    % Highlight the float solution
    plot(N_hat(1), N_hat(2), 'ro', 'MarkerSize', 8, 'LineWidth', 2, ...
        'DisplayName', 'Float Solution');

    % Annotate the plot
    xlabel('N1', 'FontSize', 14); % Label for the x-axis
    ylabel('N2', 'FontSize', 14); % Label for the y-axis
    title('Elliptical Search Space (rounded method) for Integer Ambiguity Candidates', 'FontSize', 16); % Title
    legend('FontSize', 12, 'Location', 'best'); % Add legend with appropriate font size
    grid on; % Add grid

    % Display the total number of valid candidates
    disp(['Number of candidates within the ellipse: ', num2str(size(candidates, 1))]);

    hold off;
end
