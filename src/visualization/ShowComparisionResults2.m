function ShowComparisionResults2(State,State_Init,State2,State_Init2,State3,State_Init3,cur_pos,start_k,end_k,E_withRegen,E_withoutRe,T_real,T_sys)
%State_CVP
%位置|速度|时间|力|真实时间|松弛变量z>1/辅助变量W=max(Fe,0)
global T_set;
global start_pos;
global end_pos;
global step_s;
global pro_v;
global F_maxcurve;
global NN;
global SpdLimit
global startStation;
global endStation;
%% 空间域展开
current_size=end_k-start_k+1;
s=zeros(1,current_size);
s(1,1)=cur_pos;
if start_pos>end_pos
    for i=1:1:current_size-1
        s(1,i+1)=s(1,i)-step_s;
    end
else
    for i=1:1:current_size-1
        s(1,i+1)=s(1,i)+step_s;
    end
end
[gradient,horizontal_height]=GetGradientCrossSection(start_pos,end_pos,step_s);
[Neu_Section,Neu_Section_index]=GetNeuralSection(1,NN);
%% 分图-中文 
%位置-速度图
figure()
% 设置整个图窗的位置和大小[左下角起点坐标的横坐标，纵坐标，图窗高度，宽度]
%set(gcf,'position',[100,100,700,400],'color','w');
%速度图窗
% 第一个小图在图窗中的位置和大小[小图左下角在大图窗的横坐标，纵坐标，小图窗的高度，宽度]
handle(1) = subplot('position',[0.1,0.48,0.8,0.5]);
 % 激活左边的轴
yyaxis left; 
p1=plot(State(:,1)/1000,State(:,2).*3.6,'-','Color',[0 76 123]/255,'LineWidth',3);%实际系统
hold on
p1_2=plot(State2(:,1)/1000,State2(:,2).*3.6,'-','Color',[0 119 107]/255,'LineWidth',3);%实际系统
hold on
p1_3=plot(State3(:,1)/1000,State3(:,2).*3.6,'-','Color',[138 68 99]/255,'LineWidth',3);%实际系统
hold on

p2=plot(State(:,1)/1000,SpdLimit(start_k:end_k),':','Color',[64 77 91]/255,'LineWidth',2.5);%限速
hold on

p3=plot(State_Init(:,1)/1000,State_Init(:,2).*3.6,':','Color',[104 138 76]/255,'LineWidth',2.5);%初始猜想
hold on
p3_2=plot(State_Init2(:,1)/1000,State_Init2(:,2).*3.6,':','Color',[0 135 213]/255,'LineWidth',2.5);%初始猜想
hold on
p3_3=plot(State_Init3(:,1)/1000,State_Init3(:,2).*3.6,':','Color',[201 99 67]/255,'LineWidth',2.5);%初始猜想
hold on

[row,~]=size(Neu_Section_index);
if row~=0
    for i=1:1:row
        if i==1
            p4=fill([Neu_Section(i,1)/1000 Neu_Section(i,2)/1000 Neu_Section(i,2)/1000 Neu_Section(i,1)/1000],[-1 -1 361 361],[231,229,223]/255/2,'FaceAlpha',0.4,'EdgeAlpha',0);
        else
            P45=fill([Neu_Section(i,1)/1000 Neu_Section(i,2)/1000 Neu_Section(i,2)/1000 Neu_Section(i,1)/1000],[-1 -1 361 361],[231,229,223]/255/2,'FaceAlpha',0.4,'EdgeAlpha',0);
        end
        hold on 
    end
end
ylabel('\fontname{宋体}速度(km/h)','Fontsize',12);
ylim([0,360]);
set(gca,'ycolor','k');
set(gca,'yticklabel',[0:50:350],'fontsize',12);% 规定轴坐标的标尺间隔和标尺字号大小
% 激活右边的轴
yyaxis right;
color=[153 184 107]/255;
p5=fill([State(:,1)'/1000,State(end:-1:1,1)'/1000],[horizontal_height,zeros(1,NN)],color,'FaceAlpha',0.8,'EdgeAlpha',0.5);
set(gca,'ycolor','k');
ylim([0,100])
set(gca,'yticklabel',[0:20:100],'fontsize',12);% 规定轴坐标的标尺间隔和标尺字号大小
ylabel('\fontname{宋体}相对海拔(m)','Fontsize',12);

%横坐标
legend([p1,p1_2,p1_3,p2,p3,p3_2,p3_3,p4,p5],'最大能力初始猜想优化结果','MIQP初始猜想优化结果','SCP初始猜想优化结果','线路限速','初始猜想-最大能力','初始猜想-MIQP','初始猜想-SCP','电分相区','坡道切面示意图','Fontname','宋体','Orientation','horizontal','Location','south')
xlim([start_pos/1000,end_pos/1000]);
set(gca,'xtick',[]);%去掉小图窗的横坐标尺度

%控制力图窗
handle(2) = subplot('position',[0.1,0.16,0.8,0.3]);
F1=plot(State(:,1)/1000,State(:,4),'-','Color',[0 76 123]/255,'LineWidth',2.5);%实际系统控制力
hold on
F1_2=plot(State2(:,1)/1000,State2(:,4),'-','Color',[0 119 107]/255,'LineWidth',2.5);%实际系统控制力
hold on
F1_3=plot(State3(:,1)/1000,State3(:,4),'-','Color',[138 68 99]/255,'LineWidth',2.5);%实际系统控制力
hold on

F2=plot(State_Init(:,1)/1000,State_Init(:,4),':','Color',[104 138 76]/255,'LineWidth',2.5);%名义系统控制力
hold on
F2_2=plot(State_Init2(:,1)/1000,State_Init2(:,4),':','Color',[0 135 213]/255,'LineWidth',2.5);%名义系统控制力
hold on
F2_3=plot(State_Init3(:,1)/1000,State_Init3(:,4),':','Color',[201 99 67]/255,'LineWidth',2.5);%名义系统控制力
hold on

F3=plot(State(:,1)/1000,GetTractionForce(State(:,2).*3.6),'m','Color',[193 118 149]/255,'LineWidth',2.5);
hold on
F4=plot(State(:,1)/1000,-GetMaxBrakeForce(State(:,2).*3.6),'c','Color',[138 99 167]/255,'LineWidth',2.5);
[row,~]=size(Neu_Section_index);
if row~=0
    for i=1:1:row
        if i==1
            F5=fill([Neu_Section(i,1)/1000 Neu_Section(i,2)/1000 Neu_Section(i,2)/1000 Neu_Section(i,1)/1000],[-300 -300 301 301],[231,229,223]/255/2,'FaceAlpha',0.4,'EdgeAlpha',0);
        else
            P55=fill([Neu_Section(i,1)/1000 Neu_Section(i,2)/1000 Neu_Section(i,2)/1000 Neu_Section(i,1)/1000],[-300 -300 301 301],[231,229,223]/255/2,'FaceAlpha',0.4,'EdgeAlpha',0);
        end
        hold on 
    end
end
hold on
F6=plot(State(:,1)/1000,zeros(1,NN),':','Color',[59 72 86]/255,'LineWidth',2.5);%零基准线
hold off
xlim([start_pos/1000,end_pos/1000]);
ylim([-200,260]);
legend([F1,F1_2,F1_3,F2,F2_2,F2_3,F3,F4,F5],'最大能力初始猜想优化结果','MIQP初始猜想优化结果','SCP初始猜想优化结果','初始猜想-最大能力','初始猜想-MIQP','初始猜想-SCP','最大牵引力','最大制动力','电分相区','Fontname','宋体','Orientation','horizontal','Location','south')
ylabel('\fontname{宋体}力(kN)','Fontsize',10);
xlabel('\fontname{宋体}位置(km)','fontsize',12);
set(gca,'xtick',[]);%去掉小图窗的横坐标尺度
set(gca,'xtick',[200:50:350],'fontsize',12);
%% 风格2
color1 = [56, 117, 60]/255;%墨绿色
color2 = [255, 218, 131]/255;%淡黄色
color3 = [210, 164, 79]/255;%卡其色
color4 = [152, 112, 28]/255;%棕色
color5 = [243, 252, 242]/255;%浅绿
color6 = [255, 248, 227]/255;%浅卡其色
color7 = [79, 69, 55]/255;%深棕色

figure();
% 设置整个图窗的位置和大小[左下角起点坐标的横坐标，纵坐标，图窗高度，宽度]
set(gcf,'position',[300,100,700,400],'color','w');

%速度图窗
% 第一个小图在图窗中的位置和大小[小图左下角在大图窗的横坐标，纵坐标，小图窗的高度，宽度]
handle(1) = subplot('position',[0.15,0.48,0.8,0.5]);
%优化结果
p2=plot(State(:,1)/1000,State(:,2).*3.6,'linewidth',2,'color',color4);
hold on;
%限速曲线
p1=plot(State(:,1)/1000,SpdLimit(start_k:end_k),'--','linewidth',2,'color','k');
%初始猜想
p3=plot(State_Init(:,1)/1000,State_Init(:,2).*3.6,'linewidth',2,'color',color2);
xlim([start_pos-100,end_pos+100]/1000);
ylim([0,360]);
set(gca,'yticklabel',[0:50:350],'fontsize',12);% 规定轴坐标的标尺间隔和标尺字号大小
set(gca,'xtick',[]);%去掉小图窗的横坐标尺度
ylabel('\fontname{宋体}速度(km/h)','Fontsize',12);
legend([p2,p3,p1],'优化速度','初始猜想','线路限速','Fontname','宋体','Orientation','horizontal','Location','south');% 'NumColumns',3
% 标注对应线型的名称，orientation可以用来规定图例是横向分布还是纵向分布，也可以规定是几列几行的分布形式
% location是固定图例在图窗中的位置，不确定的时候可以用best，它会自己选一个不遮挡线条的位置

%控制力图窗
handle(2) = subplot('position',[0.15,0.16,0.8,0.3]);
%对比牵制力
p5=stairs(State(:,1)/1000,State(:,4),'linewidth',1.5,'color',color2);
hold on;
%优化牵制力
p4=stairs(State_Init(:,1)/1000,State_Init(:,4),'linewidth',2,'color',color3);
xlim([start_pos-100,end_pos+100]/1000);
ylim([min(State(:,4))-50,max(State(:,4))+50]);
ylabel('\fontname{宋体}力(kN)','Fontsize',10);
legend([p4,p5],'优化结果','初始猜想结果','fontname','宋体','fontsize',10,'location','north','orientation','horizontal');
xlabel('\fontname{宋体}位置(km)','fontsize',12);
set(gca,'xtick',[]);%去掉小图窗的横坐标尺度
set(gca,'xtick',[200:50:350],'fontsize',12);

end
