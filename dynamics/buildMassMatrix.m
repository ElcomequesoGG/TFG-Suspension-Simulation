function M = buildMassMatrix(params)
N = params.N; 
M = zeros(3*N);

for i = 1:N
    m = params.mass(i);
    M(3*i-2:3*i, 3*i-2:3*i) = m * eye(3);
end
end
