/SuspensionModel/
│
├── main.m
├── suspensionODE.m
│
├── /geometry/
│     ├── jointToCartesian.m
│     ├── buildB.m
│     ├── buildBdot.m
│     ├── constraintJacobians.m
│     └── particleCoordinates.m  (optional)
│
├── /dynamics/
│     ├── buildMassMatrix.m
│     ├── externalForces.m
│     ├── springForce.m
│     ├── damperForce.m
│     └── tireForce.m
│
├── /utils/
│     ├── skew.m
│     ├── blockDiag3.m
│     └── rotationUtils.m
│
└── /data/
      ├── parameters.mat
      └── particlePositions_init.mat
