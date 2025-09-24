# Convex Programming Based Tube-EMPC for High-Speed Train Control

A MATLAB implementation of Tube-based Economic Model Predictive Control (Tube-EMPC) for high-speed train control using convex programming techniques. This project provides a robust and efficient solution for optimal train trajectory planning under uncertainty.

## Features

- **Tube-based Economic Model Predictive Control (Tube-EMPC)**: Robust control considering model uncertainties
- **Standard Model Predictive Control (MPC)**: Baseline comparison implementation
- **Robust Positively Invariant (RPI) Set Computation**: Online calculation of invariant sets
- **Sequential Convex Programming (SCP)**: Efficient solution of non-convex optimization problems
- **Train Dynamics Modeling**: Comprehensive CRH380B high-speed train model
- **Visualization Tools**: Result analysis and comparison plotting

## Project Structure

```
├── src/                          # Source code
│   ├── algorithms/               # Core algorithms
│   │   ├── EMPC.m               # Tube-EMPC implementation
│   │   ├── MPC.m                # Standard MPC implementation
│   │   ├── EMPC_Step.m          # EMPC step calculation
│   │   ├── Cal_RPI.m            # RPI set computation
│   │   ├── Cal_MPCRPI.m         # MPC-specific RPI computation
│   │   ├── Cal_myRPI.m          # Custom RPI computation
│   │   └── Cal_RPI4RL.m         # RPI for reinforcement learning
│   ├── core/                    # Core system functions
│   │   ├── Global.m             # Global parameters and configuration
│   │   ├── TrainStateCalculating.m        # Train state dynamics
│   │   ├── NominalTrainStateCalculating.m # Nominal system dynamics
│   │   ├── MPCTrainStateCalculating.m     # MPC state calculation
│   │   └── CalculateOneStep.m             # Single step calculation
│   ├── optimization/            # Optimization modules
│   │   ├── SCP_InnerIteration.m          # SCP inner loop
│   │   ├── MPC_InnerIteration.m          # MPC inner loop
│   │   ├── GurobiSolve.m                 # Convex solver interface
│   │   ├── MatrixForEMPCTargetFuction.m  # EMPC objective matrix
│   │   ├── MatrixForEMPCEquation.m       # EMPC equality constraints
│   │   ├── MatrixForEMPCInequation.m     # EMPC inequality constraints
│   │   ├── MatrixForEMPCBoundaryConstraints.m # EMPC bounds
│   │   └── MatrixForMPC*.m               # MPC constraint matrices
│   ├── utils/                   # Utility functions
│   │   ├── GetSpeedLimit.m      # Speed limit extraction
│   │   ├── GetTractionForce.m   # Traction force calculation
│   │   ├── GetBasicResistance.m # Basic resistance calculation
│   │   ├── GetMaxBrakeForce.m   # Maximum brake force
│   │   ├── GetAddResistance.m   # Additional resistance
│   │   ├── GetGradientCrossSection.m # Gradient processing
│   │   ├── GetNeuralSection.m   # Neural network section
│   │   ├── MaxCapacityCurve.m   # Maximum capacity curve
│   │   ├── MaxEBrake.m          # Emergency brake calculation
│   │   ├── NLFun1.m, NLFun2.m   # Nonlinear functions
│   │   ├── ExtractResults.m     # Result extraction
│   │   ├── Polyhedron2Matrix.m  # Polyhedron conversion
│   │   ├── HEX2RGB.m           # Color conversion utility
│   │   ├── GradientJudge.m     # Gradient judgment
│   │   └── MPCGetBasicResistancePlusDisturbance.m # MPC resistance calc
│   └── visualization/           # Visualization tools
│       ├── ShowSingleOptimizeResults.m   # Single result plotting
│       ├── ShowComparisionResults2.m     # Comparison plotting
│       ├── show_EMPC_Results.m           # EMPC result visualization
│       └── showComparisionResult.m       # General comparison
├── examples/                    # Example scripts and demos
│   ├── main.m                   # Main simulation script
│   ├── simple_example.m         # Simple usage example
│   ├── test_for_evything.m      # Comprehensive test
│   ├── testfun.m               # Test functions
│   └── one_dim_random_walk.m   # Random walk example
├── data/                       # Data files and results
│   ├── JZD2_line.xlsx          # Railway line data
│   ├── *.xlsx                  # Simulation results and initial data
│   └── gurobi.log             # Solver logs
├── docs/                       # Documentation
│   ├── git_guide.md           # Git operation guide
│   └── project_overview.md    # Technical overview
├── startup.m                   # Project initialization script
├── .gitignore                  # Git ignore configuration
├── LICENSE                     # MIT license
└── README.md                   # This file
```

## Requirements

### MATLAB Toolboxes
- Optimization Toolbox
- Control System Toolbox

### Third-party Solvers
- **CVX** (recommended): Convex optimization modeling system
  - Download from: http://cvxr.com/cvx/
- **Gurobi** (optional): High-performance optimization solver
  - Academic license available at: https://www.gurobi.com/academia/
- **MPT3** (required): Multi-Parametric Toolbox for polyhedron operations
  - Download from: https://www.mpt3.org/

## Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/Convex_Programming_Based_Tube-EMPC_for_Highspeed_Train_Control.git
   cd Convex_Programming_Based_Tube-EMPC_for_Highspeed_Train_Control
   ```

2. **Install dependencies:**
   - Install CVX following instructions at http://cvxr.com/cvx/doc/install.html
   - Install MPT3 following instructions at https://www.mpt3.org/3.0/Downloads
   - (Optional) Install Gurobi and obtain academic license

3. **Setup MATLAB environment:**
   ```matlab
   % In MATLAB command window, navigate to project root and run:
   startup
   ```

## Quick Start

1. **Initialize the project:**
   ```matlab
   startup  % Sets up all necessary paths
   ```

2. **Run a simple example:**
   ```matlab
   cd examples
   simple_example  % Quick demonstration
   ```

3. **Run the main simulation:**
   ```matlab
   cd examples
   main     % Runs the complete simulation pipeline
   ```

4. **Customize parameters:**
   Edit `src/core/Global.m` to modify train parameters, route settings, and control parameters.

## Usage Examples

### Basic Tube-EMPC Simulation
```matlab
% Setup environment
startup;

% Configure simulation parameters
startStation = 1;
endStation = 4;
T_set = 1470;  % Travel time (seconds)

% Run Tube-EMPC
[State, NominalState, Disturbance_Used] = EMPC(1, E_init, start_k, end_k, ...
    start_E, start_t, end_E, T_sect, F0, delta_t_L, delta_t_U, delta_E);
```

### Compare EMPC vs MPC
```matlab
% Run both controllers and compare results
% (See examples/main.m for complete implementation)
showComparisionResult(MPC_State, EMPC_State, Reference_State, start_k, end_k);
```

### Customize Train Parameters
```matlab
% Edit Global.m for different train configurations
global M;          % Train mass (tons)
M = 410.8;         % CRH380B configuration

global MaxSpeed;   % Maximum speed (km/h)
MaxSpeed = 400;
```

## Key Algorithms

### Tube-EMPC Algorithm
The Tube-EMPC implementation provides robust control by:
1. Computing robust positively invariant (RPI) sets online
2. Formulating tube-based constraints to handle uncertainties
3. Using sequential convex programming for efficient optimization
4. Ensuring recursive feasibility and stability

### RPI Set Computation
The RPI sets are computed online using:
- Linear matrix inequalities (LMI) for stability
- Polyhedron operations for set arithmetic
- Efficient vertex enumeration for real-time performance

### Train Dynamics Model
The train model includes:
- Traction and braking force characteristics
- Speed-dependent resistance forces
- Route-specific constraints (gradients, speed limits, curves)
- Energy consumption modeling with regenerative braking

## Configuration

### Train Parameters
Key parameters in `Global.m`:
- `M`: Train mass (410.8 tons for CRH380B)
- `MaxSpeed`: Maximum operational speed (400 km/h)
- `Ft_max`: Maximum traction force (260 kN)
- `Fd_max`: Maximum braking force (154 kN)

### Route Configuration
- `startStation`, `endStation`: Route endpoints
- `T_set`: Scheduled travel time
- Speed limits, gradients, and curves loaded from external data

### Control Parameters
- `StepNum`: RPI computation horizon
- `delta_E`, `delta_t_L`, `delta_t_U`: Constraint relaxation parameters
- `Prediction_Horizon`, `Control_Horizon`: MPC parameters

## Results and Visualization

The project provides comprehensive visualization tools:
- **Speed profiles**: Comparison of different control strategies
- **Energy consumption**: Total energy and regenerative braking analysis
- **Control forces**: Traction and braking force profiles
- **Constraint satisfaction**: Verification of speed limits and timing

## Citing This Work

If you use this code in your research, please cite:

```bibtex
@article{your_paper,
  title={Convex Programming Based Tube-EMPC for High-Speed Train Control},
  author={Your Name},
  journal={Your Journal},
  year={2024}
}
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/new-feature`)
3. Commit your changes (`git commit -am 'Add new feature'`)
4. Push to the branch (`git push origin feature/new-feature`)
5. Create a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Contact

For questions or support, please contact:
- Email: your.email@university.edu
- GitHub Issues: [Project Issues](https://github.com/your-username/Convex_Programming_Based_Tube-EMPC_for_Highspeed_Train_Control/issues)

## Acknowledgments

- Research supported by [Your Institution/Grant]
- Thanks to the CVX and MPT3 development teams
- Train data based on CRH380B specifications


# Algorithm Introduction

This project provides a comprehensive implementation of a multi-objective optimal control strategy for high-speed trains, specifically designed to operate effectively under parametric uncertainty. [cite_start]The overarching goal is to enhance service quality and transportation efficiency by simultaneously optimizing for four key objectives: **safety, punctuality, energy efficiency, and driving smoothness**[cite: 7].

To tackle this challenge, the project formulates the train's operation as a nonlinear, non-convex optimal control problem. [cite_start]This problem is then addressed using a robust **Economic Model Predictive Control (EMPC)** framework, which is adept at handling multi-objective and multi-constraint problems under uncertainty[cite: 24, 29]. [cite_start]A significant contribution of this work is the convexification of the complex control problem into a computationally tractable model, enabling efficient and reliable solutions[cite: 30].

---

## 1. Problem Formulation

This section establishes the mathematical foundation for the train control problem, including the dynamic model, operational constraints, and the formal definition of the optimal control problem.

### 1.1 Train Model Under Uncertainty

#### Classic Train Model
[cite_start]The longitudinal dynamics of the train are represented by a single-point mass model, governed by Newton's equations of motion[cite: 39, 40]. The fundamental equations are:

$$
\frac{ds}{dt} = v \quad (1)
$$

$$
(m + m\gamma)\frac{dv}{dt} = F_{trac}(v, u_{trac}) - F_{brak}(v, u_{brak}) - R_{gen}(v) - R_{add}(s) \quad (2)
$$

Where:
- [cite_start]$s$ is the position of the train, and $v$ is its velocity[cite: 42].
- [cite_start]$m$ is the train mass, and $\gamma$ is the rotating mass factor[cite: 42].
- [cite_start]$F_{trac}$ and $F_{brak}$ are the traction and braking forces applied to the train[cite: 42].
- [cite_start]$R_{gen}$ is the general train resistance, and $R_{add}$ is the additional line resistance[cite: 42].
- [cite_start]$t$ is the traversed time[cite: 42].

The traction and braking forces are determined by control coefficients $u_{trac}$ and $u_{brak}$:

$$
F_{trac} = u_{trac} \cdot F_{trac,max}(v) \quad (3)
$$
$$
F_{brak} = u_{brak} \cdot F_{brak,max}(v) \quad (4)
$$

[cite_start]where $u_{trac}, u_{brak} \in [0, 1]$ and $F_{trac,max}(v)$, $F_{brak,max}(v)$ are the maximum available forces, which are functions of train speed[cite: 43, 44].

The general train resistance is expressed as a quadratic function of velocity:

$$
R_{gen}(v) = c_0 + c_1v + c_2v^2 \quad (5)
$$

[cite_start]where $c_0, c_1, c_2$ are empirically determined coefficients[cite: 45, 46].

The additional line resistance is the sum of gradient, curve, and tunnel resistances:

$$
R_{add}(s) = R_{grad}(s) + R_{curv}(s) + R_{tunl}(s) \quad (6)
$$

#### Stochastic Factors
[cite_start]In real-world operations, parameters such as train mass, forces, and resistance are subject to uncertainty[cite: 51, 52]. [cite_start]This research focuses on the uncertainties in **traction force** and **general train resistance**, which have a significant impact on control performance[cite: 53]. [cite_start]These uncertainties are modeled as a random disturbance term $w$ conforming to a bounded or truncated normal distribution[cite: 54, 55]:

$$
w \sim TN(\mu, \sigma^2, a, b) \quad (7)
$$

[cite_start]Where $\mu, \sigma, a,$ and $b$ are the mean, standard deviation, and the lower and upper bounds of the distribution, respectively[cite: 56].

### 1.2 Operational Constraints

- [cite_start]**Safety Constraint:** The train speed $v(s)$ must never exceed the line speed limit $V_{lim}(s)$ at any position[cite: 61].
  $$
  v(s) \le V_{lim}(s) \quad (8)
  $$

- [cite_start]**Punctuality Constraint:** The total journey time $T_f$ must be within an allowed margin $\Delta t$ of the scheduled time $T_{set}$[cite: 64, 65].
  $$
  T_{set} - \Delta t \le T_f \le T_{set} + \Delta t \quad (9)
  $$

- **Other Constraints:**
  - [cite_start]The train must start and end its journey with zero speed[cite: 68].
    $$
    v(s_0) = 0, \quad v(s_f) = 0 \quad (10)
    $$
  - [cite_start]The applied control force $F(u)$ is limited between the maximum traction and braking forces[cite: 70].
    $$
    -F_{brak,max}(v) \le F(u) \le F_{trac,max}(v) \quad (11)
    $$
  - [cite_start]In neutral zones ($s \in S_{NA}$), no traction force can be applied[cite: 72, 73].
    $$
    F(u) \le 0, \quad \forall s \in S_{NA} \quad (12)
    $$

### 1.3 Optimal Control Problem Formulation

[cite_start]By discretizing the system dynamics with respect to position, the problem is formulated as finding a control sequence $U = \{u_0, ..., u_{N-1}\}$ that minimizes the objective function $J$[cite: 75, 77].

**Objective Function:**
$$
\min_{U} J = \sum_{k=0}^{N-1} \left( p_1 \frac{F_{trac,k} \Delta s}{\eta_{trac}} + p_1 \frac{F_{eb,k} \Delta s}{\eta_{eb}} - p_1 F_{reg,k} \alpha_{reg} \Delta s + p_2 \frac{(u_k - u_{k-1})^2}{(\Delta s/v_k)^2} \right) \quad (13)
$$
subject to the discretized system dynamics and constraints:
$$
x_{k+1} = A_k x_k + B_k u_k + w_k \quad (14)
$$
$$
x_k \in \mathcal{X}_k, \quad u_k \in \mathcal{U}_k, \quad w_k \in \mathcal{W} \quad (15)
$$
[cite_start]where $x_k$ is the state (speed and time), $u_k$ is the control input, $w_k$ is the uncertainty, $\mathcal{X}_k, \mathcal{U}_k, \mathcal{W}$ are the feasible sets for state, control, and uncertainty, respectively[cite: 76]. [cite_start]The terms in $J$ represent traction energy consumption, electrical braking energy consumption, regenerated energy, and jerk (smoothness)[cite: 79].

---

## 2. Solution Method

The formulated problem is a nonlinear, non-convex, multi-objective optimal control problem under uncertainty. [cite_start]To solve it, we utilize the **Robust Tube-based Economic Model Predictive Control (Tube-EMPC)** method[cite: 81, 82].

### 2.1 Overview of Robust Tube-EMPC

[cite_start]The core idea of Tube-EMPC is to separate the control of the uncertain actual system from a deterministic nominal system[cite: 84].

- **Actual System Dynamics:** $x_{k+1} = f(x_k, u_k, w_k)$
- [cite_start]**Nominal System Dynamics:** $\bar{x}_{k+1} = f(\bar{x}_k, \bar{u}_k, 0)$ [cite: 85]

The control of the actual system is achieved in two parts:
1.  [cite_start]**Nominal Control ($\bar{u}_k$):** An optimal control sequence is computed for the nominal system to satisfy the economic objectives[cite: 87, 91].
2.  [cite_start]**Feedback Control:** A feedback law $K$ is used to steer the actual state $x_k$ towards the nominal state $\bar{x}_k$, ensuring that $x_k$ always remains within a robust invariant set (the "tube") $S$ centered on $\bar{x}_k$[cite: 87].
    $$
    u_k = \bar{u}_k + K(x_k - \bar{x}_k) \quad (16)
    $$
    $$
    x_k \in \bar{x}_k \oplus S \quad (17)
    $$
    [cite_start]where $\oplus$ denotes the Minkowski sum[cite: 88].

[cite_start]To guarantee constraint satisfaction for the actual system, the constraints for the nominal system are tightened using the Pontryagin difference ($\ominus$)[cite: 90]:
$$
\bar{x}_k \in \mathcal{X}_k \ominus S \quad (18)
$$
$$
\bar{u}_k \in \mathcal{U}_k \ominus K S \quad (19)
$$

At each sampling location, Tube-EMPC solves the following finite horizon optimal control problem for the nominal system:
$$
\min_{\bar{U}} \sum_{j=k}^{k+N_p-1} l_e(\bar{x}_j, \bar{u}_j) + F(\bar{x}_{k+N_p}) \quad (20)
$$
[cite_start]subject to the tightened constraints and nominal dynamics[cite: 91, 92]. The first element of the optimal control sequence is then applied.

### 2.2 Problem Reformulation and Convexification

The original problem is reformulated into a convex Tube-EMPC model.

#### Objective Function
[cite_start]The objective function is transformed by introducing an auxiliary variable to handle the logical choices in energy calculation and adding a quadratic terminal penalty term $F(\cdot)$ to ensure stability[cite: 100, 101]. The reformulated objective is:
$$
\min \sum_{j=k}^{k+N_p-1} l_{convex}(\bar{x}_j, \bar{u}_j, \text{aux}_j) + F(\bar{x}_{k+N_p}) \quad (21)
$$

#### State Equations
- [cite_start]**Velocity/Kinetic Energy Dynamics:** To reduce nonlinearity, the velocity state $v$ is replaced by kinetic energy $e = \frac{1}{2}mv^2$[cite: 103]. [cite_start]The resulting non-convex polynomial equation for kinetic energy, $\bar{e}_{j+1} = g(\bar{e}_j, \bar{u}_j)$, is convexified using a first-order Taylor expansion around a conjectured solution $(\tilde{e}_j, \tilde{u}_j)$[cite: 103, 104]:
  $$
  \bar{e}_{j+1} \le g(\tilde{e}_j, \tilde{u}_j) + \nabla g(\tilde{e}_j, \tilde{u}_j)^T \begin{pmatrix} \bar{e}_j - \tilde{e}_j \\ \bar{u}_j - \tilde{u}_j \end{pmatrix} \quad (22)
  $$
- [cite_start]**Time Dynamics:** Convex relaxation techniques are used to transform the time equation into a linear equation with an additional convex inequality, involving an introduced relaxation variable[cite: 105, 106].

#### Control Constraints
- [cite_start]The non-convex constraints in the traction constant power region are transformed into convex constraints using the same convex relaxation method[cite: 108, 109].
- The full set of control constraints is expressed as a closed polytopic set $\mathcal{P}_u$. [cite_start]This set is then tightened for the nominal system using the N-step online reachable set $\mathcal{R}_j$[cite: 112]:
  $$
  \bar{u}_j \in \mathcal{P}_u \ominus K\mathcal{R}_j \quad (23)
  $$
  [cite_start]where $\mathcal{R}_{j+1} = (A+BK)\mathcal{R}_j \oplus \mathcal{W}$, with $\mathcal{R}_0 = \{0\}$[cite: 113]. [cite_start]The feedback gain $K$ is computed using an LQR algorithm[cite: 113].

#### State Constraints
- [cite_start]The punctuality (time) constraints are convexified: the upper bound using convex relaxation and the lower bound using convex approximation (linearization)[cite: 115].
- All state constraints are reformulated in terms of kinetic energy and collected into a closed polytopic set $\mathcal{P}_x$. [cite_start]This set is tightened similarly to the control constraints[cite: 119]:
  $$
  \bar{x}_j \in \mathcal{P}_x \ominus \mathcal{R}_j \quad (24)
  $$
- [cite_start]The problem includes a terminal constraint set $\mathcal{X}_f$ for the nominal state to ensure recursive feasibility, which is derived using the maximum robust invariant set[cite: 118].

### 2.3 Algorithm Design

[cite_start]A two-layer algorithm based on **Sequential Convex Programming (SCP)** is designed to solve the problem efficiently at each sampling position to meet the needs of actual train control. [cite: 123] The algorithm is structured as follows:

-   **Outer Loop (Tube-EMPC Iteration):** This is the main control loop that executes at each discrete position step along the journey. Its primary responsibilities are:
    1.  [cite_start]**State Update:** Receives the current measured state of the actual train system. [cite: 125]
    2.  [cite_start]**Feedback Control Law Calculation:** Computes the feedback gain matrix $K$ for the feedback controller. [cite: 125]
    3.  [cite_start]**Online Reachable Set Calculation:** Computes the sequence of reachable sets ($\mathcal{R}_j$) required for tightening the state and control constraints for the nominal system over the prediction horizon. [cite: 125]

-   **Inner Loop (SCP for NLP):** This loop is responsible for solving the nonlinear programming (NLP) problem formulated in the previous sections. Since direct solution is intractable, it employs an iterative SCP approach:
    1.  [cite_start]**Convexification:** The non-convex problem is transformed into a convex optimization problem using the convex approximation and relaxation techniques described earlier (e.g., Taylor expansion around the solution from the previous iteration). [cite: 125]
    2.  [cite_start]**Solving the Convex Problem:** The resulting convex problem is solved using standard, efficient solvers to find the optimal control and state trajectory for the nominal system. [cite: 125]
    3.  **Convergence Check:** The algorithm checks if the error between the current solution and the previous one has converged below a certain threshold. If not, it updates the linearization point with the new solution and repeats the convexification and solving steps. [cite_start]If it has converged, the inner loop terminates. [cite: 125]

Once the inner loop converges, the first element of the calculated optimal control sequence for the nominal system is applied to the actual train system via the feedback law ($u_k = \bar{u}_k^* + K(x_k - \bar{x}_k)$). [cite_start]The train moves to the next position, and the entire process repeats until the destination is reached. [cite: 121, 125]

## 3. Conclusions

[cite_start]To achieve the safe, punctual, energy-efficient, and smooth operation of high-speed trains under the influence of uncertain factors, this study first establishes the multi-objective optimal control problem of high-speed train operations. [cite: 159] [cite_start]After that, the robust Tube-EMPC approach, which possesses the capability to deal with multi-objective optimal control problems and uncertain factors, is employed to solve the problem. [cite: 160] [cite_start]The original problem is then reformulated as a convex Tube-EMPC model, followed by the design of an algorithm for its solution. [cite: 161]

[cite_start]Simulation experiments conducted under realistic line conditions validate the effectiveness of the proposed method in achieving the safe and punctual operation of high-speed trains under the influence of uncertain factors. [cite: 162] [cite_start]Furthermore, a comparative simulation performed between the proposed approach and the tracking-type robust-MPC verifies the superiority of the proposed approach in achieving energy-efficient and smooth operation. [cite: 163] [cite_start]The focus of this study is to provide technical support for train-assisted driving and autonomous driving, further advancing the implementation of autonomous driving technology. [cite: 164]
