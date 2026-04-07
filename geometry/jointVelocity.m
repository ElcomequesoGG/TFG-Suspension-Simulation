function dq = jointVelocity(theta, dtheta, params)
B = buildB(theta, params);
dq = B * dtheta;
end
