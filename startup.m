%% STARTUP SCRIPT FOR TUBE-EMPC TRAIN CONTROL PROJECT
% This script sets up the necessary paths for the project
% Run this script before using any functions from this project

% Add all source directories to MATLAB path
addpath(genpath('src'));
addpath('examples');
addpath('data');

% Display setup information
fprintf('=======================================================\n');
fprintf('Tube-EMPC for High-Speed Train Control Project\n');
fprintf('=======================================================\n');
fprintf('Paths added successfully!\n');
fprintf('Available modules:\n');
fprintf('  - Core: Train dynamics and state calculation\n');
fprintf('  - Algorithms: EMPC, MPC, and RPI computation\n');
fprintf('  - Optimization: SCP iteration and matrix formulation\n');
fprintf('  - Utils: Helper functions and utilities\n');
fprintf('  - Visualization: Result plotting and comparison\n');
fprintf('\nRun examples/main.m to start the simulation\n');
fprintf('Run examples/simple_example.m for a quick demo\n');
fprintf('=======================================================\n');

% Check if required toolboxes are available
if license('test', 'Optimization_Toolbox')
    fprintf('✓ Optimization Toolbox detected\n');
else
    warning('⚠ Optimization Toolbox not found - some features may not work');
end

if exist('cvx_version', 'file')
    fprintf('✓ CVX detected\n');
else
    warning('⚠ CVX not found - convex optimization may not work');
end

if exist('gurobi', 'file')
    fprintf('✓ Gurobi detected\n');
else
    warning('⚠ Gurobi not found - some optimization features may not work');
end

fprintf('=======================================================\n');