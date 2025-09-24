clc;
clear all;

% Ensure paths are set up correctly
if ~exist('Cal_RPI', 'file')
    addpath(genpath('../src'));
end

Global;
global NN;
global T_set;
global delta_T;
global start_pos;
global SpdLimit;
global step_s;
global startStation;
global endStation;

%% ������������Ϊ������ʼ����
%|��������
%0-��Ч���� 10-ǣ�� 20-���� 30-���� 40-�ƶ�
[s,pro_v_km,f,T,mode]=MaxCapacityCurve();
figure(1)
subplot(1,2,1)
plot(s,SpdLimit,'--r','LineWidth',1.5)
hold on
plot(s,pro_v_km,':g','LineWidth',1.5)
hold on 
plot(mode(:,2),mode(:,1)*10,'--b','LineWidth',1.0)
legend('����','������������','����')
subplot(1,2,2)
plot(s,f,'r','LineWidth',1.5)
[Neu_Section,Neu_Section_index]=GetNeuralSection(1,NN);
%% ���Բ��伯�벻��ʽԼ��֮��ת��
% Z=W;
% kz=k*Z;
% u_vertex=[-200;267];
% U = Polyhedron(u_vertex);
% U_R=U-kz;
%% ȫ���Ż�����������
current_k=1;
end_k=NN;
current_E=0.5;
current_t=0;
end_E=1;
T_sect=T_set;
cur_pos=start_pos;
flag_Ini=0;

filename1=strcat('../data/MIQP_Result',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
filename2=strcat('../data/SCP_Result-',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if flag_Ini==1
    State_init=readmatrix(filename1);
    InitialV=State_init(:,2);
    E_init=0.5.*(InitialV(current_k:end_k)).^2;
elseif flag_Ini==2
    State_init=readmatrix(filename2);
    InitialV=State_init(:,2);
    E_init=0.5.*(InitialV(current_k:end_k)).^2;
else
    E_init=0.5.*(pro_v_km(current_k:end_k)./3.6).^2;
    InitialV=pro_v_km./3.6;
    InitialV=InitialV';
end
current_size=end_k-current_k+1;

F0=260;
delta_E=0.5;
delta_t_L=10;%12���������Ի���ʱ������Լ�� T_end>=Tset-delta��̫С��ʹ�������޽�
delta_t_U=1;
%11���ɳڱ�����ʱ������Լ����T_end<=����(ds*Z(s))<=Tset+delta��һֱ�������ڹ�����(�����Ľ����ǿ��������ģ�������ʵʱ������С�ķ���ƫ�룬��������Լ����ʩ�ӵĻ�
current_error=[0;0];
%%���߿ɴ�³�����伯�ļ���
StepNum=1;

[RPI,K,Z_Matrix,K_Matrix,KZ_robust_Matrix]=Cal_RPI(StepNum,current_k,end_k,E_init,current_error);

% figure()
% for i=1:StepNum+1
%     plot(RPI{1,i}+([(i-1)*100;(i-1)*100]))
%     hold on
% end
% writematrix(Z_Matrix,'Z_Matrix.xlsx');
% writematrix(K_Matrix,'K_Matrix.xlsx');
% writematrix(KZ_robust_Matrix,'KZ_robust_Matrix.xlsx');

Z_Matrix=zeros(2,2,StepNum+1);
KZ_robust_Matrix=zeros(2,StepNum);
Error_Threshold=(T_sect-current_t)*0.005;
[E_withRegen,E_withoutRe,T_real,T_sys,State_CVP]=SCP_InnerIteration(2,current_k,end_k,current_E,current_t,end_E,T_sect,E_init,cur_pos,F0,delta_t_L,delta_t_U,delta_E,KZ_robust_Matrix,Z_Matrix);

%State_CVP
%λ��|�ٶ�|ϵͳ����ʱ��|��|��ʵʱ��|�ɳڱ���z>1/v|��������W=max(Fe,0)|E
% figure()
% plot(State_CVP(:,1),abs(1./State_CVP(:,2)-State_CVP(:,6)))
% figure()
% plot(State_CVP(:,1),abs(0.5.*State_CVP(:,2).*State_CVP(:,2)-State_CVP(:,8)))

%State_Init
State_Init=[s',InitialV,T',(f./1000)'];
ShowSingleOptimizeResults(State_CVP,State_Init,cur_pos,current_k,end_k,E_withRegen,E_withoutRe,T_real,T_sys);
SCP_State=[State_CVP(:,1),State_CVP(:,2),State_CVP(:,5),State_CVP(:,4)];


filename_State=strcat('../data/SCP_Result-SCPInit-2-',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if ~exist(filename_State,'file')
    writematrix(SCP_State,filename_State);
end

%λ��|�ٶ�|ʱ��|��
State1=readmatrix(strcat('../data/SCP_Result-MAXInit-2-',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx'));
State_Init1=[s',InitialV,T',(f./1000)'];

State2=readmatrix(strcat('../data/SCP_Result-MIQPInit-2-',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx'));
State_Init2=readmatrix(strcat('../data/MIQP_Result',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx'));

State3=readmatrix(strcat('../data/SCP_Result-SCPInit-2-',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx'));
State_Init3=readmatrix(strcat('../data/SCP_Result-',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx'));

ShowComparisionResults2(State1,State_Init1,State2,State_Init2,State3,State_Init3,cur_pos,current_k,end_k,E_withRegen,E_withoutRe,T_real,T_sys)
%% ����ĳ���㵽�յ����Ż�
% current_k=620;
% end_k=NN;
% current_E=1.984110e+02;
% current_t=9.457980e+02;
% end_E=1;
% T_sect=T_set;
% cur_pos=276158;
% flag_Ini=0;
% filename=strcat('../data/InitialGuess',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
% if flag_Ini==0
%     State_init=readmatrix(filename);
%     InitialV=State_init(:,2);
%     E_init=0.5.*(InitialV(current_k:end_k)).^2;
% else
%     E_init=0.5.*(v1_qt(current_k:end_k)./3.6).^2;
%     InitialV=v1_qt./3.6;
% end
% current_size=end_k-current_k+1;
% F0=-1.249683e+02;
% delta_E=50;
% delta_t_L=50;
% delta_t_U=1;
% current_error=[10;-5];
% 
% % ���߿ɴ�³�����伯�ļ���
% StepNum=2;
% tic
% [RPI,K,Z_Matrix,K_Matrix,KZ_robust_Matrix]=Cal_myRPI(StepNum,current_k,end_k,E_init,current_error);
% toc
% 
% tic
% Error_Threshold=(T_sect-current_t)*0.005;
% [E_real,T_real,t_end,Fe,v,t,W,s,t_real,s_variables]=SCP_InnerIteration(2,current_k,end_k,current_E,current_t,end_E,T_sect,E_init,cur_pos,F0,delta_t_L,delta_t_U,delta_E,KZ_robust_Matrix,Z_Matrix);
% toc
% 
% ShowSingleOptimizeResults(InitialV*3.6,cur_pos,Fe,v,t,W,E_real,T_real,t_end,current_size,s_variables);

%% EMPC����
% ���Ե�ȫ��
start_k=1;
end_k=NN;
start_E=1;
start_t=0;
end_E=1;
T_sect=T_set;
F0=260;
filename=strcat('../data/InitialGuess',num2str(startStation),'-',num2str(endStation),'-',num2str(990),'.xlsx');
State_init=readmatrix(filename);
InitialV=State_init(:,2);
E_init=0.5.*(InitialV(start_k:end_k)).^2;

delta_E=40;
delta_t_L=150;%12���������Ի���ʱ������Լ�� T_end>=Tset-delta��̫С��ʹ�������޽�
delta_t_U=1;
[State,NominalState,Disturbance_Used]=EMPC(1,E_init,start_k,end_k,start_E,start_t,end_E,T_sect,F0,delta_t_L,delta_t_U,delta_E);
start_k=1;
end_k=NN;
[EMPC_E_real,EMPC_E_init_,EMPC_RMS_a_real,EMPC_RMS_a_init]=show_EMPC_Results(State(1:NN,:),NominalState(1:NN,:),State_init(1:NN,:),start_k,end_k);


%% Tube-EMPC�����洢��չʾ
%����
filename_State=strcat('../data/EMPCState-S1-',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if ~exist(filename_State,'file')
    writematrix(State,filename_State);
end

filename_NominalState=strcat('../data/EMPCNorminalState-S1-',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if ~exist(filename_NominalState,'file')
    writematrix(NominalState,filename_NominalState);
end

filename_Disturbance=strcat('../data/EMPCDisturbance-S1-',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if ~exist(filename_Disturbance,'file')
    writematrix(Disturbance_Used',filename_Disturbance);
end
%չʾ
filename_State=strcat('../data/EMPCState-S1-',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if exist(filename_State,'file')
    EMPCState_read=readmatrix(filename_State);
end
filename_NominalState=strcat('../data/EMPCNorminalState-S1-',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if exist(filename_NominalState,'file')
    EMPCNorminalState_read=readmatrix(filename_NominalState);
end

filename_iniState=strcat('../data/InitialGuess',num2str(startStation),'-',num2str(endStation),'-',num2str(990),'.xlsx');
if exist(filename_iniState,'file')
    EMPCState_init_read=readmatrix(filename_iniState);
end

start_k=1;
end_k=NN;
[EMPC_E_real,EMPC_E_init_,EMPC_RMS_a_real,EMPC_RMS_a_init]=show_EMPC_Results(EMPCState_read(1:NN,:),EMPCNorminalState_read(1:NN,:),EMPCState_init_read(1:NN,:),start_k,end_k);


%% ������MPC-�����Ż�����-ͨ��7.19
clc;
clear all;
Global;
global NN;
global T_set;
global delta_T;
global start_pos;
global SpdLimit;
global step_s;
global startStation;
global endStation;

F_start=-3.550137e+01;
delta_E=300;
delta_t=300;
cur_k=625;
preEnd_k=626;
cur_E=2.138856e+01;
cur_t=9.851842e+02;

filename_iniState=strcat('../data/EMPCState',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if exist(filename_iniState,'file')
    State_init_read=readmatrix(filename_iniState);
end
E_Ref_init=0.5.*State_init_read(:,2).*State_init_read(:,2);
t_Ref_init=State_init_read(:,3);


curpos=State_init_read(cur_k,1);
%%���߿ɴ�³�����伯�ļ���
StepNum=2;
current_error=[10;-5];
[RPI,K,Z_Matrix,K_Matrix,KZ_robust_Matrix]=Cal_RPI(StepNum,cur_k,preEnd_k,E_Ref_init(cur_k:preEnd_k),current_error);

% KZ_robust_Matrix=zeros(2,StepNum);
% Z_Matrix=zeros(2,2,StepNum+1);

[E_real,T_real,t_end,Fe,v,t,W,s,t_real,s_variables]=MPC_InnerIteration(F_start,curpos,cur_k,preEnd_k,cur_E,E_Ref_init(preEnd_k),cur_t,t_Ref_init(preEnd_k),E_Ref_init(cur_k:preEnd_k),t_Ref_init(cur_k:preEnd_k),delta_E,delta_t,KZ_robust_Matrix,Z_Matrix);

plot(s,v,'r')
hold on
plot(s,State_init_read(cur_k:preEnd_k,2),':b')
%% ������MPC-ȫ�ֲ���
clc;
clear all;
Global;
global NN;
global T_set;
global delta_T;
global start_pos;
global SpdLimit;
global step_s;
global startStation;
global endStation;
start_k=1;
end_k=NN;
start_E=1;
start_t=0;
end_E=1;
F_start=260;
delta_E=300;
delta_t=300;
Control_Horizen=1;
Prediction_Horizon=5;

% filename_iniState=strcat('../data/EMPCState',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
filename_iniState=strcat('../data/SCP_Result',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if exist(filename_iniState,'file')
    State_init_read=readmatrix(filename_iniState);
end

E_Ref_init=0.5.*State_init_read(:,2).*State_init_read(:,2);
t_Ref_init=State_init_read(:,3);
F_Ref_init=State_init_read(:,4);
E_Ref_init(625)=13;
filename_Disturbance=strcat('../data/EMPCDisturbance',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if exist(filename_Disturbance,'file')
    Disturbance_Used=readmatrix(filename_Disturbance);
end
[MPCState,MPCNominalState]=MPC(Disturbance_Used,Control_Horizen,Prediction_Horizon,E_Ref_init,t_Ref_init,start_k,end_k,start_E,start_t,F_start,delta_E,delta_t);
 %% Tube-MPC�����洢��չʾ
%�洢
filename_State=strcat('../data/MPCState',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if ~exist(filename_State,'file')
    writematrix(MPCState,filename_State);
end

filename_NominalState=strcat('../data/MPCNorminalState',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if ~exist(filename_NominalState,'file')
    writematrix(MPCNominalState,filename_NominalState);
end

%չʾ
filename_State=strcat('../data/MPCState',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if exist(filename_State,'file')
    MPCState_read=readmatrix(filename_State);
end
filename_NominalState=strcat('../data/MPCNorminalState',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if exist(filename_NominalState,'file')
    MPCNorminalState_read=readmatrix(filename_NominalState);
end
filename_iniState=strcat('../data/EMPCState',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if exist(filename_iniState,'file')
    MPCState_init_read=readmatrix(filename_iniState);
end

start_k=1;
end_k=NN;
[MPC_E_real,MPC_E_init_,MPC_RMS_a_real,MPC_RMS_a_init]=show_EMPC_Results(MPCState_read(1:NN,:),MPCNorminalState_read(1:NN,:),MPCState_init_read(1:NN,:),start_k,end_k);

%% MPC-EMPC�Ա�
% ��ȡEMPC����
filename_EMPCState=strcat('../data/EMPCState',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if exist(filename_EMPCState,'file')
    EMPC_State=readmatrix(filename_EMPCState);
end
filename_MPCState=strcat('../data/MPCState',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if exist(filename_MPCState,'file')
    MPC_State=readmatrix(filename_MPCState);
end

filename_RefState=strcat('../data/SCP_Result',num2str(startStation),'-',num2str(endStation),'-',num2str(T_set),'.xlsx');
if exist(filename_RefState,'file')
    Reference_State4MPC=readmatrix(filename_RefState);
end
start_k=1;
end_k=NN;
showComparisionResult(MPC_State,EMPC_State,Reference_State4MPC,start_k,end_k)
