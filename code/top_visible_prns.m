function satellite_indices = top_visible_prns(OBS, n_epochs, n_prn)

    % Compute visibility count for each PRN
    visibility_counts = zeros(1, n_prn);
    for prn = 1:n_prn
        visibility_counts(prn) = sum(~isnan(OBS(:, prn, 1))); % Count visible epochs
    end

    % Sort PRNs based on visibility count
    [sorted_counts, sorted_indices] = sort(visibility_counts, 'descend');

    % Display top 6 PRNs
    fprintf('Top 6 most visible PRNs:\n');
    for i = 1:6
        fprintf('PRN %d: %d epochs\n', sorted_indices(i), sorted_counts(i));
        satellite_indices(i) = sorted_indices(i);
    end
end
