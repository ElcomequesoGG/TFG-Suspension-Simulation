function [q_free0, v_free0] = initFreeState(model)
%INITFREESTATE Summary of this function goes here
%   Detailed explanation goes here

q_free0 = zeros(3*numel(model.FREEPOINTS),1);
for k = 1:numel(model.FREEPOINTS)
    q_free0(3*k-2:3*k) = model.posMap(model.FREEPOINTS{k});
end
v_free0 = zeros(size(q_free0));

end