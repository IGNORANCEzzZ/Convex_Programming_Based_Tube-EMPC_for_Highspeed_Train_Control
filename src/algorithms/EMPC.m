function [State,NominalState,Disturbance_Used]=EMPC(Control_Horizen,E_init,start_k,end_k,start_E,start_t,end_E,T_sect,F_start,delta_t_L,delta_t_U,delta_E)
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
Disturbance_Used=zeros(1,current_size);
while(current_k<current_size)

%% 矩阵构建 
    sprintf('已经推进到第%d步，总共%d步',current_k,current_size)
    sprintf('current_k=%d',current_k)
    sprintf('current_v_Nominal=%d',(2*current_E_Nominal)^0.5)
    sprintf('current_t_Nominal=%d',current_t_Nominal)
    sprintf('current_pos=%d',current_pos)
    sprintf('F0_Nominal=%d',F0_Nominal)
    sprintf('current_E_Nominal=%d',current_E_Nominal)
    sprintf('E_init=%d',E_init(1))


    %适合在线可达集合
    StepNum=2;
    current_error=[current_E-current_E_Nominal;current_t-current_t_Nominal];
    [RPI,K,Z_Matrix,K_Matrix,KZ_robust_Matrix]=Cal_RPI(StepNum,current_k,end_k,E_init,current_error);
    
%     Z_Matrix_tmp=readmatrix('Z_Matrix.xlsx');
%     Z_Matrix=Z_Matrix_tmp(:,1);
%     KZ_robust_Matrix_tmp=readmatrix('KZ_robust_Matrix.xlsx');
%     KZ_robust_Matrix=KZ_robust_Matrix_tmp(:,1);

    %位置|速度|时间|力|真实时间|松弛变量z>1/v | 辅助变量W=max(Fe,0)
    [E_withRegen,E_withoutRe,T_real,T_sys,State_CVP]=SCP_InnerIteration(1,current_k,end_k,current_E_Nominal,current_t_Nominal,end_E,T_sect,E_init,current_pos,F0_Nominal,delta_t_L,delta_t_U,delta_E,KZ_robust_Matrix,Z_Matrix);
    s=State_CVP(:,1)';
    v=State_CVP(:,2)';
    Fe=State_CVP(:,4)';
%     figure()
%     plot(s,v,'Color','r','LineWidth',1.5)
%     hold on
%     plot(s,(E_init.*2).^0.5,':g','LineWidth',1.5)
%     if current_k>=550
%         figure()
%         plot(s,v,'Color','r','LineWidth',1.5)
%         hold on
%         plot(s,(E_init.*2).^0.5,':g','LineWidth',1.5)
%     end
    %% 拿优化的点直接当作计算的序列去测试迭代推进的准确性
%     z=current_k+Control_Horizen;
%     if Control_Horizen<1
%         Control_Horizen=1;
%     end
%     
%     if z>current_size
%         Control_Horizen=current_size-current_k;
%     end
% 
%     if current_k+Control_Horizen==current_size
%         %最后一个点放进最后的结果矩阵
%         % s(m)| v(m/s)| t(s) | F(kN)
%         State(current_k:current_k+Control_Horizen,1)=s(1,1:Control_Horizen+1);
%         State(current_k:current_k+Control_Horizen,2)=v(1,1:Control_Horizen+1);
%         State(current_k:current_k+Control_Horizen,3)=t_iter(1,1:Control_Horizen+1);
%         State(current_k:current_k+Control_Horizen,4)=Fe(1,1:Control_Horizen+1);
%     else
%         %最后一个点不要放进最后的结果矩阵
%         % s(m)| v(m/s)| t(s) | F(kN)
%         State(current_k:current_k+Control_Horizen,1)=s(1,1:Control_Horizen+1);
%         State(current_k:current_k+Control_Horizen,2)=v(1,1:Control_Horizen+1);
%         State(current_k:current_k+Control_Horizen,3)=t_iter(1,1:Control_Horizen+1);
%         State(current_k:current_k+Control_Horizen,4)=Fe(1,1:Control_Horizen+1);
%     end
%     current_E=0.5*State(current_k+Control_Horizen,2)^2;
%     current_t=State(current_k+Control_Horizen,3);
%     current_E_Nominal=current_E;
%     current_t_Nominal=current_t;
%     current_pos=State(current_k+Control_Horizen,1);
%     E_init=0.5.*(v(1+Control_Horizen:end)).^2;
%     F0=State(current_k+Control_Horizen-1,4);
%     F0_Nominal= F0;
%     current_k=current_k+Control_Horizen;
%     NominalState=State;
    %% 正常EMPC
    %state_next的长度是Control_Horizen+1
    %CalculateOneStep这个函数是会对Control_Horizen进行修改，如果current_k+Control_Horizen超出了current_size就会被缩减
    
    %使用名义模型进行解算——没有扰动
    [Nominal_state_next,Control_Horizen_Nominal] = NominalTrainStateCalculating(s,Fe,current_k,current_v_Nominal,current_t_Nominal,Control_Horizen); 
   
    % 位置（m）|速度（m/s）|时间(s) | F(kN)
    Nominal_state_next(1,1)=s(1);
    Nominal_state_next(1,2)=current_v_Nominal;
    Nominal_state_next(1,3)=current_t_Nominal;
    Nominal_state_next(1,4)=Fe(1);
    Nominal_state_next(2,1)=s(2);
    Nominal_state_next(2,2)=v(2);
    Nominal_state_next(2,3)=State_CVP(2,3);
    Nominal_state_next(2,4)=Fe(2);

    %使用随机模型进行解算——有扰动
    [state_next,Control_Horizen,disturbance_k] = TrainStateCalculating(s,Fe,current_k,current_v,current_t,Nominal_state_next,Control_Horizen,K_Matrix); 
    Disturbance_Used(1,current_k)=disturbance_k;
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