function [state_next,Control_Horizen] = MPCTrainStateCalculating(Disturbance_used,s,F_Predict,current_k,current_v,current_t,Nominal_state_next,Control_Horizen,K_Matrix)
%这个函数的作用是计算x+dx或x-dx处的速度，取决于Forward的值
%输入参数：
     %F，预测模型的到的预测控制力序列,kN
     %current_k：当前index
     %current_v：当前速度,m/s
     %current_t：当前时间，s
     %Control_Horizen,控制区间，大于等于1
%输出参数：
     %state_next，未来的状态（速度|时间）序列
%%
global M;       %列车总重 t
global g;       %重力加速度
global step_s;   %距离步长 m
global wj;
global NN;
global E_b;
global Neu_Section_index;
[row_neu,~]=size(Neu_Section_index);
%%
if current_k<1
    current_k=1;
elseif current_k>NN-1
    current_k=NN-1;
end
end_k=current_k+Control_Horizen;
if Control_Horizen<1
    Control_Horizen=1;
end
if end_k>NN
    Control_Horizen=NN-current_k;
end
%% 
%s=zeros(1,current_size);
%current_size=end_k-current_k+1;
% 位置（m）|速度（m/s）|时间(s) | F(kN)
state_next=[zeros(Control_Horizen+1,1) zeros(Control_Horizen+1,1) zeros(Control_Horizen+1,1) zeros(Control_Horizen+1,1)];
state_next(1,2)=current_v;
state_next(1,3)=current_t;
% F_Predict(1:Control_Horizen)=F_Predict(1:Control_Horizen)+(K_Matrix(current_k,:)*[0.5*current_v^2-current_E_Nominal;current_t-current_t_Nominal]);
% state_next(1:Control_Horizen,4)=F_Predict(1:Control_Horizen);

state_next(Control_Horizen+1,4)=0;
state_next(1,1)=s(1);

preSpeed=current_v;
for i=1:1:Control_Horizen
%     index_now=current_k+i-1;%适合 最小鲁棒不变集场景 
    %index_now=1;这个适合强化学习
    index_now=i;%这个适合在线可达

% 对实际系统也加上过分相约束
    flag_InNeuSection=0;
    if row_neu~=0
        for jj=1:1:row_neu
            if current_k>=Neu_Section_index(jj,1) && current_k<=Neu_Section_index(jj,2)
                flag_InNeuSection=1;
                break;
            end
        end
    end
    if flag_InNeuSection==0
        F_Predict(i)=F_Predict(i)+(K_Matrix(index_now,:)*[0.5*current_v^2-0.5*Nominal_state_next(i,2)^2;current_t-Nominal_state_next(i,3)]);
    else
        F_Predict(i)=0;
    end
 
    % 实际系统不加
    %F_Predict(i)=F_Predict(i)+(K_Matrix(index_now,:)*[0.5*current_v^2-0.5*Nominal_state_next(i,2)^2;current_t-Nominal_state_next(i,3)]);
    
%     nominal_current_v=Nominal_state_next(i,2);
%     nominal_current_t=Nominal_state_next(i,3);
%     sprintf('add= %d',(K_Matrix(index_now,:)*[0.5*current_v^2-0.5*nominal_current_v^2;current_t-nominal_current_t]))
%     sprintf('Real F_Predict2= %d',F_Predict(i))

    state_next(i,4)=F_Predict(i);
    state_next(i+1,1)=s(i+1);
    [BasicForce] = MPCGetBasicResistancePlusDisturbance(preSpeed*3.6,Disturbance_used);
    BasicForce=BasicForce*M*g*10^-3;%kN有扰动
%     BasicForce=GetBasicResistance(preSpeed*3.6)*M*g*10^-3;%kN没有扰动
    AdditionalForce=wj(index_now)*M*g*10^-3;%kN
    F_total=F_Predict(i)-BasicForce-AdditionalForce;%kN
    a=F_total/M;
    zz=preSpeed*preSpeed+2*step_s*a;%m/s 
    if zz<0
        zz=0;
    end
    curspeed=sqrt(zz);%m/s
    %第一种计算时间的方案
    if preSpeed==0 && curspeed==0
        delta_t1=0;
        delta_t2=0;
    elseif preSpeed==0 && curspeed~=0
        delta_t1=0;
        delta_t2=(1/curspeed)*4;
    elseif preSpeed~=0 && curspeed==0
        delta_t1=(1/preSpeed)*4;
        delta_t2=0;
    else
        delta_t1=(1/preSpeed);
        delta_t2=(1/curspeed);
    end

    delta_t=0.5*step_s*(delta_t1+delta_t2);
    current_t=current_t+delta_t;
    state_next(i+1,2)= curspeed;
    state_next(i+1,3)= current_t;
    preSpeed=curspeed;
    current_v=curspeed;
end

end