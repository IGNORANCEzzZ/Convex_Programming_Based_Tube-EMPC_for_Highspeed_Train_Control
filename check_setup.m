%% PROJECT SETUP VERIFICATION SCRIPT
% This script verifies that all paths and dependencies are correctly set up

fprintf('=======================================================\n');
fprintf('Verifying Project Setup...\n');
fprintf('=======================================================\n');

%% 1. Check if startup was run
if ~exist('Cal_RPI', 'file')
    fprintf('⚠ Running startup script to set paths...\n');
    startup;
else
    fprintf('✓ Paths already configured\n');
end

%% 2. Verify core functions exist
core_functions = {'Global', 'TrainStateCalculating', 'NominalTrainStateCalculating'};
fprintf('\nChecking core functions:\n');
for i = 1:length(core_functions)
    if exist(core_functions{i}, 'file')
        fprintf('  ✓ %s\n', core_functions{i});
    else
        fprintf('  ✗ %s - NOT FOUND\n', core_functions{i});
    end
end

%% 3. Verify algorithm functions exist
algorithm_functions = {'EMPC', 'MPC', 'Cal_RPI', 'SCP_InnerIteration'};
fprintf('\nChecking algorithm functions:\n');
for i = 1:length(algorithm_functions)
    if exist(algorithm_functions{i}, 'file')
        fprintf('  ✓ %s\n', algorithm_functions{i});
    else
        fprintf('  ✗ %s - NOT FOUND\n', algorithm_functions{i});
    end
end

%% 4. Check data files
data_files = {'data/JZD2_line.xlsx'};
fprintf('\nChecking data files:\n');
for i = 1:length(data_files)
    if exist(data_files{i}, 'file')
        fprintf('  ✓ %s\n', data_files{i});
    else
        fprintf('  ✗ %s - NOT FOUND\n', data_files{i});
    end
end

%% 5. Check required toolboxes
fprintf('\nChecking toolboxes:\n');
if license('test', 'Optimization_Toolbox')
    fprintf('  ✓ Optimization Toolbox\n');
else
    fprintf('  ⚠ Optimization Toolbox - NOT AVAILABLE\n');
end

if license('test', 'Control_Toolbox')
    fprintf('  ✓ Control System Toolbox\n');
else
    fprintf('  ⚠ Control System Toolbox - NOT AVAILABLE\n');
end

%% 6. Check third-party dependencies
fprintf('\nChecking third-party dependencies:\n');
if exist('cvx_version', 'file')
    fprintf('  ✓ CVX\n');
else
    fprintf('  ⚠ CVX - NOT FOUND (install from http://cvxr.com/cvx/)\n');
end

if exist('gurobi', 'file')
    fprintf('  ✓ Gurobi\n');
else
    fprintf('  ⚠ Gurobi - NOT FOUND (optional)\n');
end

try
    % Try to create a simple polyhedron to test MPT3
    vertices = [0 0; 1 0; 0 1];
    P = Polyhedron(vertices);
    fprintf('  ✓ MPT3 (Polyhedron operations)\n');
catch
    fprintf('  ⚠ MPT3 - NOT WORKING (install from https://www.mpt3.org/)\n');
end

%% 7. Test basic functionality
fprintf('\nTesting basic functionality:\n');
try
    % Test if Global.m can be executed
    run('src/core/Global.m');
    fprintf('  ✓ Global configuration loaded\n');
catch ME
    fprintf('  ✗ Global configuration failed: %s\n', ME.message);
end

%% Summary
fprintf('\n=======================================================\n');
fprintf('Setup verification completed!\n');
fprintf('If you see any ✗ or ⚠ symbols above, please:\n');
fprintf('1. Install missing toolboxes/dependencies\n');
fprintf('2. Check file paths and permissions\n');
fprintf('3. Refer to README.md for detailed setup instructions\n');
fprintf('=======================================================\n');