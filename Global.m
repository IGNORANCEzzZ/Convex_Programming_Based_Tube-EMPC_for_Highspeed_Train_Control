%% 机车固定参数
global alpha_Re; %再生制动利用率
alpha_Re=0.7;
global Eta;%机车效率
Eta=0.9;
global g;%N/kg
g=9.81; 
global Y;%回转质量系数
Y=0.06;
global M;
M=410.8; %列车总重，t(k*kg)
global MaxSpeed;
MaxSpeed=400; %列车最大速度，km/h
global MaxSpeed_ms;
MaxSpeed_ms=350/3.6;
global Auxiliary_Power;
Auxiliary_Power=600;%kw
%% 最大牵引、制动力、加速度约束
global Fd_max; %单位KN
Fd_max=154;
global Ft_max; %单位KN
Ft_max=260;
global a_max;%单位m/s^2
a_max=1;
global a_min;%单位m/s^2
a_min=-1;
% global delta_ft_max;
% delta_ft_max=150;%KN
% global delta_ft_min;
% delta_ft_min=-150;%KN
%% 端点约束
global v0;
v0=0;
global vend;
vend=0;
global Fe0;
Fe0=Ft_max;%初始的列车牵引力-制动力???
global t0;
t0=0;
%% 步长、最大矩阵阶数
global step_s;%单位，m
step_s=100;
global startStation;
startStation=1;
global endStation;
endStation=4;
global Station;
Station = xlsread('JZD2_line','车站')*1000;%km->m;
global start_pos;
start_pos=Station(startStation,1);
global end_pos;
end_pos=Station(endStation,1);
global NN;
NN=ceil(abs(start_pos-end_pos)/step_s)+1;
global N;%x轴，距离离散点数
N=ceil(abs(start_pos-end_pos)/step_s);
global predicted_step_size;%最小预测步长
predicted_step_size=5;
%% 多区间相关参数
global IsStop%用以表征是否中间车站停车
IsStop=0;
global direction;%上行-1 下行-2
if end_pos>start_pos %公里标递增，下行
    direction=2;
else
    direction=1;
end
%% 准点约束
global T_set;%秒
T_set=1470; 
global delta_T;
delta_T=0.005*T_set;%秒
% global lambda_T;%时间惩罚因子
% lambda_T=3500;
global t_exp; %子区间期望运行时间，单位s
v_average=abs(start_pos-end_pos)/T_set;%平均速度，m/s
%t_exp=step_s/v_average;
t_exp=0;
%% 速度精度、速度离散点数
global step_v;
step_v=0.1;%m/s
global Speed_N;
Speed_N=ceil(MaxSpeed/3.6/step_v);
%% 预先读取的限速、坡度、曲线信息
global SpeedLimit;
SpeedLimit_tmp=xlsread('JZD2_line','限速');
SpeedLimit=[round(SpeedLimit_tmp(:,1)*1000) SpeedLimit_tmp(:,3) round(SpeedLimit_tmp(:,2)*1000)];
global Gradient;
Gradient_tmp = xlsread('JZD2_line','坡道');
Gradient=[round(Gradient_tmp(:,1)*1000) Gradient_tmp(:,3) round(Gradient_tmp(:,2)*1000)];
global Curve;
Curve_tmp = xlsread('JZD2_line','曲线'); 
Curve=[round(Curve_tmp(:,1)*1000) Curve_tmp(:,4) round(Curve_tmp(:,2)*1000)];
global Neutral;
Neutral_tmp=xlsread('JZD2_line','电分相');
Neutral=[round(Neutral_tmp(:,1)*1000)  Neutral_tmp(:,2)];
global Gradient_After_Judge;
[Gradient_After_Judge]=GradientJudge();

%% 预先得到的空间离散化的限速、线路附加阻力、坐标轴，最大能力曲线(ATP防护曲线)
global wj;% 1:N+1
global gradient_after_judge;
[wj,gradient_after_judge,~]=GetAddResistance();%wj的单位n/KN，有N+1个数据，最后一个数据是0，没有用

global SpdLimit;
[SpdLimit]=GetSpeedLimit(IsStop);

% 最大能力
global pro_v;
global dis_s;
global F_maxcurve;
[dis_s,pro_v_tmp,F_maxcurve,T,mode]=MaxCapacityCurve();
pro_v=pro_v_tmp./3.6;%km/h->m/s
%% 列车参数(原参数和速度有关的都是km/h的参数，转化成成m/s所对应的参数)
%% CRH380B牵引特性
%牵引特性，单位KN
%直线部分ft=a*v+b 
global at1;
at1=0*3.6;
global bt1;
bt1=Ft_max;

global at2;
at2=-0.227*3.6;%km/h->m/s
global bt2;
bt2=260;
%反比例曲线部分ft=Ct/v
global ct;%km/h->m/s
ct=33120/3.6;

%制动特性，单位KN
%直线部分fd=a*v+b
%制动特性，单位KN
%直线部分fd=a*v+b

%% CR450 减速度制动
% global ad1;
% ad1=0.0135*M*3.6;
% global bd1;
% bd1=0.315*M;
% 
% global ad2;
% ad2=0*M*3.6;
% global bd2;
% bd2=0.45*M;
% 
% global ad3;
% ad3=-0.00213*M*3.6;
% global bd3;
% bd3=0.79*M;
% 
% global ad4;
% ad4=-0.00079*M*3.6;
% global bd4;
% bd4=0.468571*M;
% 
% global ad5;
% ad5=0*M*3.6;
% global bd5;
% bd5=0.45*M;

%% CRH380B综合制动
% global ad1;
% ad1=0*3.6;
% global bd1;
% bd1=360;
% 
% global ad2;
% ad2=172*3.6;
% global bd2;
% bd2=-2220;
% 
% global ad3;
% ad3=0*3.6;
% global bd3;
% bd3=532;
% 
% global ad4;
% ad4=-1.68*3.6;
% global bd4;
% bd4=649.6;
% 
% global ad5;
% ad5=-0.6522*3.6;
% global bd5;
% bd5=526.3;
%% CRH380B 减速制动特性
global ad1;
ad1=0*M*3.6;
global bd1;
bd1=0.3735*M;

global ad2;
ad2=-0.00135*M*3.6;
global bd2;
bd2=0.468*M;

global ad3;
ad3=0.0009974*M*3.6;
global bd3;
bd3=0.2802*M;

global ad4;
ad4=-0.0009957*M*3.6;
global bd4;
bd4=0.5154*M;

global ad5;
ad5=0*M*3.6;
global bd5;
bd5=0.3735*M;

%基本运行阻力N/KN
%w0=a+bv+cv2(原参数和速度有关的都是km/h的参数，转化成成m/s所对应的参数)
%% CRH380B 基本运行阻力
global basic_a
basic_a=0.55;
global basic_b;
basic_b=0.003622*3.6;
global basic_c
basic_c=0.0001099*3.6*3.6;

%% 分相区域
global Neu_Section_index;
[Neu_Section,Neu_Section_index]=GetNeuralSection(1,NN);


