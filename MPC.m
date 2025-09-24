function [State,NominalState]=MPC(Disturbance_Used,Control_Horizen,Prediction_Horizon,E_Ref_init,t_Ref_init,start_k,end_k,start_E,start_t,F_start,delta_E,delta_t)
global NN;
global start_pos;
global step_s;
global T_set;

current_size=end_k-start_k+1;
% s(m)| v(m/s)| t(s) | F(kN)
State=[zeros(current_size,1) zeros(current_size,1) zeros(current_size,1) zeros(current_size,1)];
NominalState=[zeros(current_size,1) zeros(current_size,1) zeros(current_size,1) zeros(current_size,1)];

current_k=start_k;

current_E=start_E;
current_E_Nominal=start_E;
current_v_Nominal=(2*start_E)^0.5;
current_v=(2*start_E)^0.5;

current_t=start_t;
current_t_Nominal=start_t;

current_pos=start_pos;
F0=F_start;
F0_Nominal=F_start;
while(current_k<current_size)

%% 矩阵构建 
    sprintf('已经推进到第%d步，总共%d步',current_k,current_size)
    sprintf('current_k=%d',current_k)
    sprintf('current_v_Nominal=%d',(2*current_E_Nominal)^0.5)
    sprintf('current_t_Nominal=%d',current_t_Nominal)
    sprintf('current_pos=%d',current_pos)
    sprintf('F0_Nominal=%d',F0_Nominal)
    sprintf('current_E_Nominal=%d',current_E_Nominal)
%    sprintf('E_init=%d',E_init(1))

    predictionEnd_k=current_k+Prediction_Horizon; 
    if predictionEnd_k>NN
        predictionEnd_k=NN;
    end
    E_ref=E_Ref_init(current_k:predictionEnd_k);
    t_ref=t_Ref_init(current_k:predictionEnd_k);
    end_E_ref=E_ref(end);
    end_t_ref=t_ref(end);
    %适合在线可达集合
    StepNum=2;
    current_error=[current_E-current_E_Nominal;current_t-current_t_Nominal];
    [RPI,K,Z_Matrix,K_Matrix,KZ_robust_Matrix]=Cal_MPCRPI(StepNum,current_k,predictionEnd_k,E_ref,current_error);
    [E_real,T_real,t_end,Fe,v,t,W,s,t_real,s_variables]=MPC_InnerIteration(F0_Nominal,current_pos,current_k,predictionEnd_k,current_E_Nominal,end_E_ref,current_t_Nominal,end_t_ref,E_ref,t_ref,delta_E,delta_t,KZ_robust_Matrix,Z_Matrix);
 
    %% 正常EMPC
    %state_next的长度是Control_Horizen+1
    %CalculateOneStep这个函数是会对Control_Horizen进行修改，如果current_k+Control_Horizen超出了current_size就会被缩减
    
    %使用名义模型进行解算——没有扰动
    [Nominal_state_next,Control_Horizen_Nominal] = NominalTrainStateCalculating(s,Fe,current_k,current_v_Nominal,current_t_Nominal,Control_Horizen); 

    %使用随机模型进行解算——有扰动
    [state_next,Control_Horizen] = MPCTrainStateCalculating(Disturbance_Used(current_k),s,Fe,current_k,current_v,current_t,Nominal_state_next,Control_Horizen,K_Matrix); 
    
    if current_k+Control_Horizen==current_size
        %最后一个点放进最后的结果矩阵
        % s(m)| v(m/s)| t(s) | F(kN)
        State(current_k:current_k+Control_Horizen,1)=state_next(1:Control_Horizen+1,1);
        State(current_k:current_k+Control_Horizen,2)=state_next(1:Control_Horizen+1,2);
        State(current_k:current_k+Control_Horizen,3)=state_next(1:Control_Horizen+1,3);
        State(current_k:current_k+Control_Horizen,4)=state_next(1:Control_Horizen+1,4);

        %名义系统
        NominalState(current_k:current_k+Control_Horizen,1)=Nominal_state_next(1:Control_Horizen+1,1);
        NominalState(current_k:current_k+Control_Horizen,2)=Nominal_state_next(1:Control_Horizen+1,2);
        NominalState(current_k:current_k+Control_Horizen,3)=Nominal_state_next(1:Control_Horizen+1,3);
        NominalState(current_k:current_k+Control_Horizen,4)=Nominal_state_next(1:Control_Horizen+1,4);
    else
        %最后一个点不要放进最后的结果矩阵
        % s(m)| v(m/s)| t(s) | F(kN)
        State(current_k:current_k+Control_Horizen,1)=state_next(1:Control_Horizen+1,1);
        State(current_k:current_k+Control_Horizen,2)=state_next(1:Control_Horizen+1,2);
        State(current_k:current_k+Control_Horizen,3)=state_next(1:Control_Horizen+1,3);
        State(current_k:current_k+Control_Horizen,4)=state_next(1:Control_Horizen+1,4);
        
        %名义系统
        NominalState(current_k:current_k+Control_Horizen,1)=Nominal_state_next(1:Control_Horizen+1,1);
        NominalState(current_k:current_k+Control_Horizen,2)=Nominal_state_next(1:Control_Horizen+1,2);
        NominalState(current_k:current_k+Control_Horizen,3)=Nominal_state_next(1:Control_Horizen+1,3);
        NominalState(current_k:current_k+Control_Horizen,4)=Nominal_state_next(1:Control_Horizen+1,4);
    end
   
    current_E=0.5*(State(current_k+Control_Horizen,2))^2;
    current_v=State(current_k+Control_Horizen,2);
    current_E_Nominal=0.5*(NominalState(current_k+Control_Horizen,2))^2;
    current_v_Nominal=NominalState(current_k+Control_Horizen,2);

    current_t=State(current_k+Control_Horizen,3);
    current_t_Nominal=NominalState(current_k+Control_Horizen,3);
    
    current_pos=State(current_k+Control_Horizen,1);
    E_init=0.5.*(v(1+Control_Horizen:end)).^2;

    F0=State(current_k+Control_Horizen-1,4);
    F0_Nominal=NominalState(current_k+Control_Horizen-1,4);

    current_k=current_k+Control_Horizen;
    disp(' ')
    disp(' ')
    disp(' ')
    disp(' ')
    disp(' ')
    disp(' ')
end
    
end