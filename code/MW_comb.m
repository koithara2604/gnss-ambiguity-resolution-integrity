function MW_comb()
    % Load observation data
    load OBS.mat; % Ensure OBS is properly structured

    % Get dimensions of OBS
    [n_epochs, n_prn, ~] = size(OBS);

    %% Checking visibility
    if exist('top_visible_prns', 'file')
        satellite_indices = top_visible_prns(OBS, n_epochs, n_prn);
    else
        warning('top_visible_prns function not found! Using default satellites.');
        satellite_indices = [6, 12, 18, 24, 30, 36]; % Manually selected PRNs
    end
    
    %% Visibility check (if function exists)
    if exist('sat_visibility', 'file')
        sat_visibility(OBS, n_epochs, n_prn);
    else
        warning('sat_visibility function not found! Skipping visibility check.');
    end

    %% Constants
    f1 = 2 * 77 * 10.23e6;  % GPS L1 frequency (Hz)
    f2 = 2 * 60 * 10.23e6;  % GPS L2 frequency (Hz)
    c = 3e8;                % Speed of light (m/s)
    
    % Compute wavelengths
    lambda1 = c / f1; % L1 wavelength (meters)
    lambda2 = c / f2; % L2 wavelength (meters)
    
    % Melbourne-Wübbena factors
    k1_L = f1 / (f1 - f2);
    k2_L = f2 / (f1 - f2);
    k1_P = f1 / (f1 + f2);
    k2_P = f2 / (f1 + f2);
    
    % Select number of satellites
    n_sat = length(satellite_indices);
    
    %% Melbourne-Wübbena combination calculation
    W = zeros(n_epochs, n_sat); % Initialize MW values

    for i = 1:n_sat
        sat_idx = satellite_indices(i);
        
        % Extract observations
        L1_phase_cycles = OBS(:, sat_idx, 1); % L1 carrier phase (cycles)
        L1_phase = L1_phase_cycles * lambda1; % Convert L1 phase to meters
        
        L2_phase_cycles = OBS(:, sat_idx, 2); % L2 carrier phase (cycles)
        L2_phase = L2_phase_cycles * lambda2; % Convert L2 phase to meters
        
        P1_code = OBS(:, sat_idx, 3); % P1 pseudorange (meters)
        P2_code = OBS(:, sat_idx, 4); % P2 pseudorange (meters)

        % Compute MW components
        L_W = (k1_L * L1_phase) - (k2_L * L2_phase);
        P_W = (k1_P * P1_code) + (k2_P * P2_code);

        % Compute Melbourne-Wübbena combination
        W(:, i) = (L_W - P_W);
    end
    
    % Plot results
    figure;
    hold on;
    for i = 1:n_sat
        plot(W(:, i), 'DisplayName', sprintf('PRN %d', satellite_indices(i)));
    end
    hold off;
    
    % Add labels, title, and legend
    xlabel('Epoch', 'FontSize', 14);
    ylabel('Melbourne-Wübbena Combination (meters)', 'FontSize', 14);
    title('Melbourne-Wübbena Combination for Selected Satellites', 'FontSize', 14);
    legend('Location', 'best', 'FontSize', 14);
    grid on;

    % Save results
    save('MW_Results.mat', 'W', 'satellite_indices');

    % Display summary statistics
    disp('Melbourne-Wübbena Combination Statistics:');
    disp(['Mean MW: ', num2str(mean(W(:))), ' meters']);
    disp(['Standard Deviation MW: ', num2str(std(W(:))), ' meters']);

end
