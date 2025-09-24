%% SIMPLE TUBE-EMPC EXAMPLE
% This script demonstrates basic usage of the Tube-EMPC algorithm
% for high-speed train control

%% Setup
clc; clear all; close all;

% Ensure paths are set up
if ~exist('Cal_RPI', 'file')
    addpath(genpath('../src'));
end

% Initialize global parameters
Global;
global NN T_set startStation endStation;

fprintf('=======================================================\n');
fprintf('Simple Tube-EMPC Example for High-Speed Train Control\n');
fprintf('=======================================================\n');
fprintf('Route: Station %d to Station %d\n', startStation, endStation);
fprintf('Scheduled time: %d seconds\n', T_set);
fprintf('Discretization points: %d\n', NN);

%% Problem Setup
start_k = 1;
end_k = NN;
start_E = 1;        % Initial kinetic energy
start_t = 0;        % Initial time
end_E = 1;          % Final kinetic energy
T_sect = T_set;     % Time section
F0 = 260;           % Initial traction force

% Control parameters
delta_E = 40;       % Energy constraint relaxation
delta_t_L = 150;    % Lower time constraint relaxation
delta_t_U = 1;      % Upper time constraint relaxation

%% Initialize Reference Trajectory
% Create a simple reference trajectory
fprintf('Generating reference trajectory...\n');
[s, pro_v_km, f, T, mode] = MaxCapacityCurve();
InitialV = pro_v_km ./ 3.6;  % Convert km/h to m/s
E_init = 0.5 .* (InitialV(start_k:end_k)).^2;

%% Run Tube-EMPC Algorithm
fprintf('Running Tube-EMPC algorithm...\n');
tic;
[State, NominalState, Disturbance_Used] = EMPC(1, E_init, start_k, end_k, ...
    start_E, start_t, end_E, T_sect, F0, delta_t_L, delta_t_U, delta_E);
computation_time = toc;

fprintf('Computation completed in %.2f seconds\n', computation_time);

%% Results Analysis
fprintf('\n=== RESULTS SUMMARY ===\n');
fprintf('Total travel time: %.1f seconds\n', State(end, 3));
fprintf('Final position: %.1f meters\n', State(end, 1));
fprintf('Maximum speed: %.1f km/h\n', max(State(:, 2)) * 3.6);

% Calculate energy consumption
total_energy = trapz(State(:, 1), State(:, 4) .* State(:, 2)) / 1000; % kWh
fprintf('Total energy consumption: %.2f kWh\n', total_energy);

%% Visualization
fprintf('\nGenerating plots...\n');

figure('Name', 'Tube-EMPC Results', 'Position', [100, 100, 1200, 800]);

% Speed profile
subplot(2, 2, 1);
plot(State(:, 1)/1000, State(:, 2)*3.6, 'b-', 'LineWidth', 2, 'DisplayName', 'Actual');
hold on;
plot(State(:, 1)/1000, NominalState(:, 2)*3.6, 'r--', 'LineWidth', 1.5, 'DisplayName', 'Nominal');
xlabel('Distance (km)');
ylabel('Speed (km/h)');
title('Speed Profile');
legend('Location', 'best');
grid on;

% Control force
subplot(2, 2, 2);
plot(State(:, 1)/1000, State(:, 4), 'g-', 'LineWidth', 2);
xlabel('Distance (km)');
ylabel('Traction Force (kN)');
title('Control Force Profile');
grid on;

% Time profile
subplot(2, 2, 3);
plot(State(:, 1)/1000, State(:, 3)/60, 'k-', 'LineWidth', 2);
xlabel('Distance (km)');
ylabel('Time (minutes)');
title('Travel Time Profile');
grid on;

% Speed vs time
subplot(2, 2, 4);
plot(State(:, 3)/60, State(:, 2)*3.6, 'm-', 'LineWidth', 2);
xlabel('Time (minutes)');
ylabel('Speed (km/h)');
title('Speed vs Time');
grid on;

%% Save Results
save_results = input('Save results to file? (y/n): ', 's');
if lower(save_results) == 'y'
    % Create results directory if it doesn't exist
    if ~exist('../data', 'dir')
        mkdir('../data');
    end
    
    % Save data
    save('../data/tube_empc_results.mat', 'State', 'NominalState', 'Disturbance_Used');
    
    % Export speed profile
    results_table = table(State(:,1), State(:,2)*3.6, State(:,3), State(:,4), ...
        'VariableNames', {'Position_m', 'Speed_kmh', 'Time_s', 'Force_kN'});
    writetable(results_table, '../data/tube_empc_results.csv');
    
    fprintf('Results saved to ../data/\n');
end

fprintf('\n=======================================================\n');
fprintf('Example completed successfully!\n');
fprintf('=======================================================\n');