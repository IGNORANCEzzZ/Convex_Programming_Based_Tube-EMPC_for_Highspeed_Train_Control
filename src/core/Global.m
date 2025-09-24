%% �����̶�����
global alpha_Re; %�����ƶ�������
alpha_Re=0.7;
global Eta;%����Ч��
Eta=0.9;
global g;%N/kg
g=9.81; 
global Y;%��ת����ϵ��
Y=0.06;
global M;
M=410.8; %�г����أ�t(k*kg)
global MaxSpeed;
MaxSpeed=400; %�г������ٶȣ�km/h
global MaxSpeed_ms;
MaxSpeed_ms=350/3.6;
global Auxiliary_Power;
Auxiliary_Power=600;%kw
%% ����ǣ�����ƶ��������ٶ�Լ��
global Fd_max; %��λKN
Fd_max=154;
global Ft_max; %��λKN
Ft_max=260;
global a_max;%��λm/s^2
a_max=1;
global a_min;%��λm/s^2
a_min=-1;
% global delta_ft_max;
% delta_ft_max=150;%KN
% global delta_ft_min;
% delta_ft_min=-150;%KN
%% �˵�Լ��
global v0;
v0=0;
global vend;
vend=0;
global Fe0;
Fe0=Ft_max;%��ʼ���г�ǣ����-�ƶ���???
global t0;
t0=0;
%% ������������������
global step_s;%��λ��m
step_s=100;
global startStation;
startStation=1;
global endStation;
endStation=4;
global Station;
% Get current script directory and construct data file path
current_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(fileparts(current_dir));
data_file = fullfile(project_root, 'data', 'JZD2_line.xlsx');

if exist(data_file, 'file')
    Station = xlsread(data_file,'站区')*1000;%km->m;
else
    % Fallback to current directory for backward compatibility
    Station = xlsread('JZD2_line','站区')*1000;%km->m;
end
global start_pos;
start_pos=Station(startStation,1);
global end_pos;
end_pos=Station(endStation,1);
global NN;
NN=ceil(abs(start_pos-end_pos)/step_s)+1;
global N;%x�ᣬ������ɢ����
N=ceil(abs(start_pos-end_pos)/step_s);
global predicted_step_size;%��СԤ�ⲽ��
predicted_step_size=5;
%% ���������ز���
global IsStop%���Ա����Ƿ��м䳵վͣ��
IsStop=0;
global direction;%����-1 ����-2
if end_pos>start_pos %����������������
    direction=2;
else
    direction=1;
end
%% ׼��Լ��
global T_set;%��
T_set=1470; 
global delta_T;
delta_T=0.005*T_set;%��
% global lambda_T;%ʱ���ͷ�����
% lambda_T=3500;
global t_exp; %��������������ʱ����λs
v_average=abs(start_pos-end_pos)/T_set;%ƽ���ٶȣ�m/s
%t_exp=step_s/v_average;
t_exp=0;
%% �ٶȾ��ȡ��ٶ���ɢ����
global step_v;
step_v=0.1;%m/s
global Speed_N;
Speed_N=ceil(MaxSpeed/3.6/step_v);
%% Ԥ�ȵõ��Ŀռ���ɢ�������٢���·���������������ᣬ������������(ATP��������)
global wj;% 1:N+1
global gradient_after_judge;
[wj,gradient_after_judge,~]=GetAddResistance();%wj�ĵ�λn/KN����N+1�����ݣ�����һ��������0��û����

global SpdLimit;
[SpdLimit]=GetSpeedLimit(IsStop);

% ��������
global pro_v;
global dis_s;
global F_maxcurve;
[dis_s,pro_v_tmp,F_maxcurve,T,mode]=MaxCapacityCurve();
pro_v=pro_v_tmp./3.6;%km/h->m/s
%% �г�����(ԭ�������ٶ��йصĶ���km/h�Ĳ�����ת���ɳ�m/s����Ӧ�Ĳ���)
%% CRH380Bǣ������
%ǣ�����ԣ���λKN
%ֱ�߲���ft=a*v+b 
global at1;
at1=0*3.6;
global bt1;
bt1=Ft_max;

global at2;
at2=-0.227*3.6;%km/h->m/s
global bt2;
bt2=260;
%���������߲���ft=Ct/v
global ct;%km/h->m/s
ct=33120/3.6;

%�ƶ����ԣ���λKN
%ֱ�߲���fd=a*v+b
%�ƶ����ԣ���λKN
%ֱ�߲���fd=a*v+b

%% CR450 ���ٶ��ƶ�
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

%% CRH380B�ۺ��ƶ�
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
%% CRH380B �����ƶ�����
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

%������������N/KN
%w0=a+bv+cv2(ԭ�������ٶ��йصĶ���km/h�Ĳ�����ת���ɳ�m/s����Ӧ�Ĳ���)
%% CRH380B ������������
global basic_a
basic_a=0.55;
global basic_b;
basic_b=0.003622*3.6;
global basic_c
basic_c=0.0001099*3.6*3.6;

%% ��������
global Neu_Section_index;
[Neu_Section,Neu_Section_index]=GetNeuralSection(1,NN);


