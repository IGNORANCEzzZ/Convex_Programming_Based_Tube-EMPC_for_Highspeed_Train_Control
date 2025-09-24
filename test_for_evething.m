%% 计算在线可达集
clc;
clear all;
Global;
global NN;
InitialV=readmatrix('InitialGuess1-3-950.xlsx');
InitialV=InitialV';
current_k=1;
end_k=NN;
E_init=0.5.*(InitialV(current_k:end_k)).^2;
current_error=[5;-5];
[RPI,K,Z_Matrix,K_Matrix,KZ_robust_Matrix]=Cal_myRPI(3,1,NN,E_init,current_error);
%% 计算最大扰动折算到时间状态方程上有多大
E=1:0.1:0.5*(350)^2;
[v]=testfun(E);
plot(E,abs(v))
y=rms(abs(v));

%% 牵引制动特性对比
clc;
clear all;
Global;
global M;
global g;
E=0:0.1:0.5*(350)^2;
[ Force1 ] = GetMaxBrakeForce( (2.*E).^0.5 );
[ Force2 ] = GetTractionForce( (2.*E).^0.5 );
figure();
plot(E,-Force1,'r','LineWidth',1.5)
hold on
plot(E,Force2,'b','LineWidth',1.5)
hold off
legend('最大牵引力','最大制动力')

V=0:1:(350);
[ Force11 ] = GetMaxBrakeForce( V );
[ Force22 ] = GetTractionForce( V );
Force22(1)=260;
line1=0.1*ones(size(Force11));
line2=-0.1*ones(size(Force11));

figure();
color=[153 184 107]/255;
plot(V,-Force11/M,'r','LineWidth',1.5)
hold on
plot(V,Force22/M,'b','LineWidth',1.5)
hold on
p5=fill([V,V(end:-1:1)],[line1,line2],'k','FaceAlpha',0.6,'EdgeAlpha',1);
p77=fill([V,V(end:-1:1)],[Force22/M,zeros(size(Force11))],'b','FaceAlpha',0.3,'EdgeAlpha',0.1);
p66=fill([V,V(end:-1:1)],[-Force11/M,zeros(size(Force11))],'r','FaceAlpha',0.3,'EdgeAlpha',0.1);
set(gca,'ycolor','k');
hold off
legend('最大牵引加速度','最大制动减速度','加速度波动范围')
xlabel('速度（km/h）')
ylabel('加/减速度（m/s^2）')
ylim([-0.5,0.8])
% set(gca,'yticklabel',[-0.4:0.1:0.8],'fontsize',12);% 规定轴坐标的标尺间隔和标尺字号大小
%% 减速度制动、电制动对比
clc;
clear all;
Global;
global M;
global g;
V=1:2:350;
[ Force11 ] = GetMaxBrakeForce( V );
[ Force22 ] = GetTractionForce( V );
[ Force33 ] = GetBasicResistance( V );

Force11PlusD=zeros(size(Force11));
Force22PlusD=zeros(size(Force11));
Force33PlusD=zeros(size(Force11));

i=1;
for V2=1:2:350
Force11PlusD(i) = GetMaxBrakeForcePlusDisturbance( V2 );
Force22PlusD(i)=GetTractionForcePlusDisturbance(V2 );
Force33PlusD(i)=GetBasicResistancePlusDisturbance( V2 );
i=i+1;
end
figure();

subplot(1,3,1)
p11=plot(V,Force22,'b','LineWidth',1.5);
hold on
p22=plot(V,Force22PlusD,'r','LineWidth',1.5,'LineStyle',':');
p22.Marker='.';
hold off
legend('默认值','实际值')
title('最大牵引力分布示意图')
xlabel('速度（km/h）')
ylabel('当前速度最大牵引力（kN）')

subplot(1,3,2)
p1=plot(V,Force11,'b','LineWidth',1.5);
hold on
p2=plot(V,Force11PlusD,'r','LineWidth',1.5,'LineStyle',':');
p2.Marker='.';
hold off
legend('默认值','实际值')
title('最大制动力分布示意图')
xlabel('速度（km/h）')
ylabel('当前速度最大制动力（kN）')

subplot(1,3,3)
p111=plot(V,Force33.*M.*g.*10^-3,'b','LineWidth',1.5);
hold on
p222=plot(V,Force33PlusD.*M.*g.*10^-3,'r','LineWidth',1.5,'LineStyle',':');
p222.Marker='.';
hold off
legend('默认值','实际值')
title('基本运行阻力分布示意图')
xlabel('速度（km/h）')
ylabel('当前速度基本运行阻力（kN）')


V=0:0.01:(400);
[ Force22 ] = MaxEBrake(V);
figure();
plot(V,Force22,'r','LineWidth',1.5)
hold off
grid on 
grid minor
title('CR450量产车电制动特性图')


V=0:0.01:(450);
[ Force11 ] = GetMaxBrakeForce( V );
[ Force22 ] = MaxEBrake(V);
figure();
plot(V,Force11,'r','LineWidth',1.5)
hold on
plot(V,Force22,'b','LineWidth',1.5)
hold off
legend('CR400动检车减速度制动特性图','CR400动检车电制动特性图')
title('制动特性对比图')
grid on 
grid minor
xlabel('速度（km/h）')
ylabel('当前速度最大制动力（kN）')
grid on 

global M;
V=0:0.01:(450);
[ Force11 ] = GetMaxBrakeForce( V );
[ Force22 ] = MaxEBrake(V);
figure();
plot(V,Force11./M,'r','LineWidth',1.5)
hold on
plot(V,Force22./M,'b','LineWidth',1.5)
hold off
legend('CR400动检车减速度制动特性图','CR450量产车电制动特性图')
title('制动特性对比图')
grid on 
grid minor
xlabel('速度（km/h）')
ylabel('当前速度最大减速度（m/s2）')
grid on 

%% 单区间曲线
clc;
Global;
global NN;
global step_s;%单位，m

data=load('OPTCurve_FixedTimeDomainMode.txt');
s_qt=data(:,1);
v_qt=data(:,2);
[r,c]=size(s_qt);
s1_qt=zeros(NN,1);
v1_qt=zeros(NN,1);
j=1;
for i=1:step_s:r
    s1_qt(j,1)=s_qt(i);
    v1_qt(j,1)=v_qt(i);
    j=j+1;
end
s1_qt(end)=s1_qt(end-1)+step_s/1000;
v1_qt(end)=0;

figure();
plot(s1_qt,v1_qt,'b','LineWidth',1.5)

%% 单步EMPC测试
clc;
clear all;
Global;
Reward_total=0;
index=1;
while 1
     a=-0.9;
     b=0.09;
     Current_Action=[a,b];
     [Next_State,Reward,Terminated]=EMPC_Step(Current_Action);
     %sprintf('Next_State.V= %d',Next_State(1), 'Next_State.T= %d',Next_State(2))
     Reward_total=Reward_total+Reward;
     if Terminated==1
         disp(' ')
         disp(' ')
         disp(' ')
     sprintf('Reward_total= %d',Reward_total)
     Reward_total=0;
     sprintf('index= %d',index)
     index=index+1;
     end
end

%% 切线函数
color1=[146 107 107]/255;
color2=[82 127 81]/255;

x=0.5:1:0.5*(100)^2;
% 定义函数
f = 1./(2^0.5*x.^0.5);
% 计算导数
df = -(2.*x).^-1.5;
plot(x,f,'linestyle','-', 'LineWidth', 2.5,'Color',color1)
hold on
% 计算切线方程
for i=1:1:5
x1 = 50+(i-1)*150; % 计算点
y1 = (2*x1)^-0.5; % 计算点上的函数值
k1=-(2.*x1).^-1.5;
y11=y1+ k1 * (x - x1);
plot(x,y11,'linestyle','--', 'LineWidth', 2.5,'Color',color2)
hold on
end
ylim([0, 0.2]); % 设置y轴范围
xlim([0, 2000]); % 设置y轴范围
legend('函数', '切线'); % 添加图例


% 
x=1:1:0.5*(100)^2;
% 定义函数
f = (2^0.5*x.^0.5);
% 计算导数
df = (2.*x).^-0.5;
% 计算切线方程
x0 = 2500; % 计算点
y0 = (2^0.5*x0.^0.5); % 计算点上的函数值
k=(2.*x0).^-0.5;
y=y0+ k * (x - x0);
plot(x,f,'linestyle','-', 'LineWidth', 2,'Color',color2/255)
hold on
plot(x,y,'r--', 'LineWidth', 2)
% ylim([0, 1]); % 设置y轴范围
line([x0 2500],[0 y0],'linestyle','--', 'Color',color1/255, 'LineWidth', 1.5)
line([0 2500],[y0 y0],'linestyle','--', 'Color',color1/255, 'LineWidth', 1.5)

%% 多面体集合加法验证
A=[1,0;0,1;0,-1];
A_=Polyhedron(A);
B=[0,0;1,1;1,-1];
B_=Polyhedron(B);
C=A_+B_;
plot(A_,'Color','r')
figure()
plot(B_,'Color','g')
figure()
plot(C,'Color','b')

%% 截断正态分布概率密度函数
%截断正态分布的概率密度函数
mu = 0;    % 均值
sigma =10; % 标准差
a = -45;    % 下限
b = 45;     % 上限
N = 100000; % 样本数量

pd = makedist('Normal','mu',mu,'sigma',sigma);
rng('shuffle')
% 将随机数截断到指定区间
x_truncated = truncate(pd, a, b);
% 生成符合截断正态分布的随机数
X = random(x_truncated, 1,N);

nbins = 50; % 区间数量
histogram(X, nbins, 'Normalization', 'pdf');
x = linspace(a, b, nbins);
y = normpdf(x, mu, sigma) ./ (normcdf((b-mu)/sigma) - normcdf((a-mu)/sigma));
hold on
plot(x, y, 'r', 'LineWidth', 2);
title('概率分布示意图')
xlabel('w')
ylabel('P(w)')
hold off

%% 画坡道纵断面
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
global end_pos;
%% 以最大能力最为迭代初始猜想
%|工况类型
%0-无效工况 10-牵引 20-恒速 30-惰行 40-制动
[s,pro_v_km,f,T,mode]=MaxCapacityCurve();
figure(1)
subplot(1,2,1)
plot(s,SpdLimit,'--r','LineWidth',1.5)
hold on
plot(s,pro_v_km,':g','LineWidth',1.5)
hold on 
plot(mode(:,2),mode(:,1)*10,'--b','LineWidth',1.0)
legend('限速','最大能力曲线','工况')
subplot(1,2,2)
plot(s,f,'r','LineWidth',1.5)
[Neu_Section,Neu_Section_index]=GetNeuralSection(1,NN);
[gradient,horizontal_height]=GetGradientCrossSection(start_pos,end_pos,step_s);

figure(2)
color=[153 184 107]/255;

p3=plot(s/1000,horizontal_height,'linewidth',2,'color','b');
p5=fill([s./1000,s(end:-1:1)./1000],[horizontal_height,zeros(1,NN)],color,'FaceAlpha',0.8,'EdgeAlpha',0.5);
ylabel('相对海拔(m)')
ylim([0,60])
set(gca,'ycolor','k');
set(gca,'xtick',[]);%去掉小图窗的横坐标尺度
xlim([start_pos-100,end_pos+100]/1000);
set(gca,'xtick',[200:50:350],'fontsize',12);