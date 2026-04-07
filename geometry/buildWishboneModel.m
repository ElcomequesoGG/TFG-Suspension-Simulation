function model = buildWishboneModel(hp)
% BUILD WISHBONE MODEL uses current (manually configured) used points and
% returns the rest lengths of the model (how?)

% hp: table with RowNames = point names, columns X,Y,Z in metres

model.USEDPOINTS  = {'A','B','C','D','E','F'};
model.FIXEDPOINTS = {'A','C','D','F'};
model.FREEPOINTS  = {'B','E'};

% Map free point name -> index in q_free
model.freeMap = containers.Map(model.FREEPOINTS, 1:numel(model.FREEPOINTS));

% Map any point name -> position (we store all; freeMap decides what is "free")
model.posMap = containers.Map;
for k = 1:numel(model.USEDPOINTS)
    nm = model.USEDPOINTS{k};
    model.posMap(nm) = hp{nm, {'X','Y','Z'}}';  % 3x1
end

% Wishbone link constraints (upper: A-B, C-B; lower: D-E, F-E, upright surrogate: B-E)
% Update manually!
model.linkPairsNames = {
    'A','B'
    'C','B'
    'D','E'
    'F','E'
    'B','E' 
};

% Rest lengths from the initial geometry
C = size(model.linkPairsNames,1);
model.linkLengths = zeros(C,1);
for i = 1:C
    a = model.linkPairsNames{i,1};
    b = model.linkPairsNames{i,2};
    model.linkLengths(i) = norm(model.posMap(a) - model.posMap(b));
end

model.tol = 1e-12;
end