function hp = loadHardpointsCSV(csvFile, subset)
% Returns table with RowNames = point names, variables X,Y,Z in metres
% Optional second argument: subset = {'A','B'} to load only those points

T = readtable(csvFile, 'TextType','string');

req = {'Name','Xmm','Ymm','Zmm'};
assert(all(ismember(req, T.Properties.VariableNames)), ...
    'CSV must contain columns: %s', strjoin(req, ', '));

T.Properties.RowNames = cellstr(T.Name);

hp = T(:, {'Xmm','Ymm','Zmm'});
hp{:,:} = hp{:,:} * 1e-3;          % mm -> m
hp.Properties.VariableNames = {'X','Y','Z'};

    if nargin == 2
        missing = subset(~ismember(subset, hp.Properties.RowNames));
        assert(isempty(missing), 'Points not found in CSV: %s', strjoin(missing, ', '));
        hp = hp(subset, :);
    end

disp('Hardpoints loaded (metres):');
disp(hp)

end