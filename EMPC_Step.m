function [Next_State,Reward,Terminated]=EMPC_Step(Current_Action)

persistent Current_State
persistent Current_K
persistent F0
persistent end_k
persistent current_E_Nominal
persistent current_t_Nominal
persistent end_E
persistent T_sect
persistent E_init
persistent current_pos
persistent F0_Nominal
persistent delta_t_L
persistent delta_t_U
persistent delta_E
persistent start_k
persistent current_size
persistent eta
persistent alpha_re
persistent Step_s
persistent currnet_k
persistent W;
persistent Z;
persistent current_error;
persistent END_K;
persistent State;
persistent NominalState;
persistent v1_qt;
persistent K_seq;
persistent Z_Matrix;
persistent KZ_robust_Matrix;
persistent StepNum;
    global NN;
if isempty(E_init)
    Global;
    Current_State=[0,0];
    current_error=[0;0];
    State=[zeros(END_K-1+1,1) zeros(END_K-1+1,1) zeros(END_K-1+1,1) zeros(END_K-1+1,1)];
    NominalState=[zeros(END_K-1+1,1) zeros(END_K-1+1,1) zeros(END_K-1+1,1) zeros(END_K-1+1,1)];
    Current_K=1;
    global NN;
    global T_set;
    global start_pos;
    global step_s;

    global Y;%回转质量系数
    global M;
    global basic_b;
    global basic_c
    global g;

    global alpha_Re;
    global Eta;
    eta=Eta;
    alpha_re=alpha_Re;
    Step_s=step_s;
    END_K=NN;

    State_init_tmp=load('State_init.mat','State_init');
    State_init=State_init_tmp.State_init;
    s1_qt=State_init(:,1);
    v1_qt=State_init(:,2);


    F0 = 260; % KN
    end_k=NN;
    start_k=1;
    currnet_k=start_k;
    current_E_Nominal=1;
    current_t_Nominal=0;
    end_E=1;
    T_sect=T_set;
    E_init=0.5.*(v1_qt).^2;
    current_pos=start_pos;
    F0_Nominal=260;

    delta_E=5;
    delta_t_L=50;
    delta_t_U=1;
    current_size=end_k-start_k+1;   
    StepNum=2;
    Z_Matrix=cell(1,StepNum);
    KZ_robust_Matrix=zeros(2,StepNum);
    
end
%%
K_seq(currnet_k,:)=Current_Action;
[RPI,Z_Matrix,KZ_robust_Matrix]=Cal_RPI4RL(StepNum,Current_K,end_k,E_init,current_error,Current_Action);

[E_withRegen,E_withoutRe,T_real,T_sys,State_CVP]=SCP_InnerIteration(1,Current_K,end_k,current_E_Nominal,current_t_Nominal,end_E,T_sect,E_init,current_pos,F0_Nominal,delta_t_L,delta_t_U,delta_E,KZ_robust_Matrix,Z_Matrix);
s=State_CVP(:,1)';
v=State_CVP(:,2)';
Fe=State_CVP(:,4)';
%使用名义模型进行解算——没有扰动
[Nominal_state_next,Control_Horizen_Nominal] = NominalTrainStateCalculating(s,Fe,Current_K,(2*current_E_Nominal)^0.5,current_t_Nominal,1);

%使用随机模型进行解算——有扰动
[state_next,Control_Horizen] = TrainStateCalculating(s,Fe,Current_K,Current_State(1),Current_State(2),Nominal_state_next,1,Current_Action);
State(currnet_k:currnet_k+1,1)=state_next(1:2,1);
State(currnet_k:currnet_k+1,2)=state_next(1:2,2);
State(currnet_k:currnet_k+1,3)=state_next(1:2,3);
State(currnet_k:currnet_k+1,4)=state_next(1:2,4);

%名义系统
NominalState(currnet_k:currnet_k+1,1)=Nominal_state_next(1:1+1,1);
NominalState(currnet_k:currnet_k+1,2)=Nominal_state_next(1:1+1,2);
NominalState(currnet_k:currnet_k+1,3)=Nominal_state_next(1:1+1,3);
NominalState(currnet_k:currnet_k+1,4)=Nominal_state_next(1:1+1,4);

%% 
Reward=0;
%% 1.能耗目标
Cost_E=(state_next(end-1,4)>0).*(state_next(end-1,4)*1000/eta*Step_s)+(state_next(end-1,4)<0).*(alpha_re*eta*state_next(end-1,4)*1000*Step_s);
%Cost_E=0;
Reward=Reward+Cost_E;
%% 2.控制力变化量代价
w_F0=1;
Cost_DeltaU=w_F0*(state_next(end-1,4)-F0)^2;
Reward=Reward+Cost_DeltaU;
%% 2.控制力代价
% w_u=1e5;
% cost_U=w_u*sum(abs(Current_Action));
% Reward=Reward+cost_U;
%% 状态更新
Next_State(1)=state_next(end,2);
current_E_Nominal=0.5*Nominal_state_next(end,2)^2;
Next_State(2)=state_next(end,3);
current_t_Nominal=Nominal_state_next(end,3);
current_error=[0.5*Next_State(1)^2-current_E_Nominal;Next_State(2)-current_t_Nominal];
%% 3. 时间-位置误差代价
w_t=1e1;
Cost_error=w_t*sum(abs(current_error));
Reward=Reward+Cost_error;
%% 
current_pos=current_pos+Step_s;
E_init=0.5.*(v(1+Control_Horizen:end)).^2;
F0=state_next(end-1,4);
F0_Nominal=Nominal_state_next(end-1,4);
currnet_k=currnet_k+1;
Current_State=Next_State;
Current_K=currnet_k;
current_size=end_k-currnet_k+1;

sprintf('已经推进到第%d步，总共%d步',currnet_k,NN-start_k+1)
sprintf('current_k=%d',currnet_k)
sprintf('current_v_Nominal=%d',(2*current_E_Nominal)^0.5)
sprintf('current_t_Nominal=%d',current_t_Nominal)
sprintf('current_pos=%d',current_pos)
sprintf('F0_Nominal=%d',F0_Nominal)
sprintf('current_E_Nominal=%d',current_E_Nominal)
sprintf('E_init=%d',E_init(1))

if currnet_k==end_k
    Terminated=1;
    clearvars -except Next_State Reward Terminated State NominalState start_k NN
    State_init_tmp=load('State_init.mat','State_init');
    State_init=State_init_tmp.State_init;
     show_EMPC_Results(State,NominalState,State_init,start_k,NN);
else
    Terminated=0;
end
end