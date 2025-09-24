function [E_real,E_init_,RMS_a_real,RMS_a_init]=show_EMPC_Results(State,NominalState,State_init,start_k,end_k)
[current_size,col]=size(State);
%% 配色
%最大能力
%名义系统
% s(m)| v(m/s)| t(s) | F(kN)
%实际系统
%牵引力外包络
%制动力外包络
global pro_v;
global NN;
global SpdLimit;
global step_s;
global gradient_after_judge;
global start_pos;
global end_pos
global Eta;
global alpha_Re;
[gradient,horizontal_height]=GetGradientCrossSection(start_pos,end_pos,step_s);
[Neu_Section,Neu_Section_index]=GetNeuralSection(1,NN);
State(:,1)=State(:,1)./1000;
NominalState(:,1)=NominalState(:,1)./1000;
Neu_Section=Neu_Section./1000;
%% 分图-英文 
%位置-速度图
figure()
yyaxis left; % 激活左边的轴
p1=plot(State(:,1),State(:,2).*3.6,'Color',[84 146 199]/255,'LineWidth',2.5);%实际系统
hold on
p2=plot(State(:,1),SpdLimit(start_k:end_k),':','Color',[64 77 91]/255,'LineWidth',2.5);%限速
hold on
p3=plot(NominalState(:,1),NominalState(:,2).*3.6,':','Color',[104 138 76]/255,'LineWidth',2.5);%名义系统
hold on
[row,~]=size(Neu_Section_index);
if row~=0
    for i=1:1:row
        if i==1
            p4=fill([Neu_Section(i,1) Neu_Section(i,2) Neu_Section(i,2) Neu_Section(i,1)],[-1 -1 361 361],[231,229,223]/255/2,'FaceAlpha',0.4,'EdgeAlpha',0);
        else
            P45=fill([Neu_Section(i,1) Neu_Section(i,2) Neu_Section(i,2) Neu_Section(i,1)],[-1 -1 361 361],[231,229,223]/255/2,'FaceAlpha',0.4,'EdgeAlpha',0);
        end
        hold on 
    end
end
ylabel('Speed(km/h)');
ylim([0,360]);
set(gca,'ycolor','k');

yyaxis right; % 激活右边的轴
color=[153 184 107]/255;
p5=fill([State(:,1)',State(end:-1:1,1)'],[horizontal_height,zeros(1,NN)],color,'FaceAlpha',0.8,'EdgeAlpha',0.5);
ylabel('相对海拔(m)')
ylim([0,60])
set(gca,'ycolor','k');

legend([p1,p2,p3,p4,p5],'Tube-REMPC轨迹','限速','名义系统轨迹','分相区','坡道')
xlim([start_pos/1000,end_pos/1000]);
xlabel('位置(km)')
title('运行速度轨迹')

% 位置-控制力图
figure()
global F_maxcurve;
F1=plot(State(:,1),State(:,4),'Color',[84 146 199]/255,'LineWidth',2.5);%实际系统控制力
hold on
F2=plot(NominalState(:,1),NominalState(:,4),':','Color',[104 138 76]/255,'LineWidth',2.5);%名义系统控制力
hold on
F3=plot(State(:,1),GetTractionForce(State(:,2).*3.6),'m','Color',[193 118 149]/255,'LineWidth',2.5);
hold on
F4=plot(State(:,1),-GetMaxBrakeForce(State(:,2).*3.6),'c','Color',[138 99 167]/255,'LineWidth',2.5);
[row,~]=size(Neu_Section_index);
if row~=0
    for i=1:1:row
        if i==1
            F5=fill([Neu_Section(i,1) Neu_Section(i,2) Neu_Section(i,2) Neu_Section(i,1)],[-300 -300 301 301],[231,229,223]/255/2,'FaceAlpha',0.4,'EdgeAlpha',0);
        else
            P55=fill([Neu_Section(i,1) Neu_Section(i,2) Neu_Section(i,2) Neu_Section(i,1)],[-300 -300 301 301],[231,229,223]/255/2,'FaceAlpha',0.4,'EdgeAlpha',0);
        end
        hold on 
    end
end
hold on
F6=plot(State(:,1),zeros(1,NN),':','Color',[59 72 86]/255,'LineWidth',2.5);%实际系统控制力
hold off
xlim([start_pos/1000,end_pos/1000]);
ylim([-200,260]);
legend([F1,F2,F3,F4,F5],'Tube-EMPC轨迹','名义系统轨迹','最大牵引力','最大制动力','分相区')
title('控制力轨迹')
xlabel('位置(km)')
ylabel('控制力(kN)')
%% 合图-中文
% figure();
% subplot(1,5,1)
% plot(State(:,1),State(:,2).*3.6,'Color','r','LineWidth',1.5);
% hold on
% plot(State(:,1),SpdLimit(start_k:end_k),':g','LineWidth',1.5);
% hold on 
% plot(State(:,1),State_init(start_k:end_k,2).*3.6,':b','LineWidth',1.5);
% hold on
% plot(NominalState(:,1),NominalState(:,2).*3.6,':','Color',[HEX2RGB('845EC2')],'LineWidth',1.5);
% legend('EMPC系统列车实际解算曲线','限速','初始参考曲线','名义系统解算曲线')
% title('位置-速度（m-km/h）')
% 
% 
% subplot(1,5,2)
% plot(State(:,1),State(:,3),'Color','r','LineWidth',1.5);
% hold on 
% plot(NominalState(:,1),NominalState(:,3),':g','LineWidth',1.5);
% title('位置-时间（m-s）')
% legend('实际系统时间曲线','名义系统时间曲线')
% 
% subplot(1,5,3)
% global F_maxcurve;
% plot(State(:,1),State(:,4),'r','LineWidth',1.5);
% hold on
% plot(State(:,1),F_maxcurve(NN-current_size+1:end)./1000,':g','LineWidth',1.5);
% hold on
% plot(NominalState(:,1),NominalState(:,4),':b','LineWidth',1.5);
% hold on
% plot(State(:,1),GetTractionForce(State(:,2).*3.6),'m','LineWidth',1.5);
% hold on
% plot(State(:,1),-GetMaxBrakeForce(State(:,2).*3.6),'c','LineWidth',1.5);
% 
% legend('列车实际控制力','最大能力曲线对应控制力','名义系统控制力','最大牵引力外包络','最大制动力外包络')
% title('位置-列车控制输入力（m-kN）')

%加速度
a=zeros(1,current_size);
a_init=zeros(1,current_size);
a(1)=0;
a_init(1)=0;
for i=2:1:current_size
    a(i)=(State(i,2)-State(i-1,2))/(State(i,3)-State(i-1,3));
    a_init(i)=(State_init(i,2)-State_init(i-1,2))/(State_init(i,3)-State_init(i-1,3));
end
%加加速度
a_=zeros(1,current_size);
a_init_=zeros(1,current_size);
for i=2:1:current_size
    a_(i)=(a(i)-a(i-1))/(State(i,3)-State(i-1,3));
    a_init_(i)=(a_init(i)-a_init(i-1))/(State_init(i,3)-State_init(i-1,3));
end

% subplot(1,5,5)
% plot(State(:,1),a_(:),'r','LineWidth',1.5)
% title('位置-加加速度（m-m/s^3）')
% subplot(1,5,4)
% plot(State(:,1),a(:),'r','LineWidth',1.5)
% title('位置-加速度（m-m/s^2）')

E_real=0;
E_init_=0;
for i=1:1:current_size-1
    E_real=E_real+(max(State(i,4),0)/Eta)*step_s+alpha_Re*Eta*min(State(i,4),0);
    E_init_=E_init_+(max(State_init(i,4),0)/Eta)*step_s+alpha_Re*Eta*min(State_init(i,4),0);
end
E_real=E_real/3600;
E_init_=E_real/3600;
a_(end)=0;
RMS_a_real=rms(a_);
a_max=max(a_);
disp('aa_max= ')
disp(a_max)    
RMS_a_init=rms(a_init_);
end