function sat_visibility(OBS, n_epochs, n_prn)
    
    % Initialize visibility matrix
    visibility = zeros(n_epochs, n_prn);
    
    % Check visibility for each satellite and epoch
    for prn = 1:n_prn
        for epoch = 1:n_epochs
            if ~isnan(OBS(epoch, prn, 1)) % Assuming non-NaN in L1 phase means visibility
                visibility(epoch, prn) = 1;
            end
        end
    end
    
    % Plot the visibility
    figure;
    hold on;
    for prn = 1:n_prn
        visible_epochs = find(visibility(:, prn)); % Find epochs where satellite is visible
        if ~isempty(visible_epochs)
            plot(visible_epochs, prn * ones(size(visible_epochs)), '.', 'DisplayName', sprintf('PRN %d', prn));
        end
    end
    hold off;
    
    % Add labels, title, and legend
    xlabel('Epoch', 'FontSize', 14);
    ylabel('Satellite PRN', 'FontSize', 14);
    title('Satellite Visibility', 'FontSize', 14);
    grid on;
    legend('Location', 'best', 'FontSize', 10);
 end