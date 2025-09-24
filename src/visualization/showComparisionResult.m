function showComparisionResult(MPC_State,EMPC_State,Reference_State4MPC,start_k,end_k)

[current_size,col]=size(MPC_State);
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

[gradient,horizontal_height]=GetGradientCrossSection(start_pos,end_pos,step_s);
[Neu_Section,Neu_Section_index]=GetNeuralSection(1,NN);
EMPC_State(:,1)=EMPC_State(:,1)./1000;
MPC_State(:,1)=MPC_State(:,1)./1000;
Neu_Section=Neu_Section./1000;
%% 分图-英文 
%位置-速度图
figure()
yyaxis left; % 激活左边的轴
p1=plot(EMPC_State(:,1),SpdLimit(start_k:end_k),':','Color',[64 77 91]/255,'LineWidth',2.5);%限速
hold on
p2=plot(EMPC_State(:,1),EMPC_State(:,2).*3.6,'-','Color',[84 146 199]/255,'LineWidth',2.5);%EMPC
hold on
p3=plot(MPC_State(:,1),MPC_State(:,2).*3.6,':','Color',[207 116 93]/255,'LineWidth',2.5);%MPC
hold on
p4=plot(MPC_State(:,1),Reference_State4MPC(:,2).*3.6,':','Color',[104 138 76]/255,'LineWidth',2);%Reference_State4MPC
hold on
[row,~]=size(Neu_Section_index);
if row~=0
    for i=1:1:row
        polyshape1=polyshape([Neu_Section(i,1) Neu_Section(i,2) Neu_Section(i,2) Neu_Section(i,1)],[0 0 360 360]);
        p5=plot(polyshape1,"FaceColor",[231,229,223]/255/2,"FaceAlpha",0.4,EdgeAlpha=0.1)
        hold on
    end
end
ylabel('速度(km/h)');
ylim([1,360]);
set(gca,'ycolor','k');


yyaxis right; % 激活右边的轴
color=[153 184 107]/255;
p6=fill([EMPC_State(:,1)',EMPC_State(end:-1:1,1)'],[horizontal_height,zeros(1,NN)],color,'FaceAlpha',0.8,'EdgeAlpha',0.5);
ylabel('相对海拔(m)')
ylim([0,60])
set(gca,'ycolor','k');

legend([p1,p2,p3,p4,p5,p6],'限速','Tube-EMPC轨迹','Tube-MPC轨迹','MPC参考曲线','分相','坡道')
xlim([start_pos/1000,end_pos/1000]);
xlabel('位置(km)')
title('运行速度轨迹')


% 位置-控制力图
figure()
global F_maxcurve;
F1=plot(EMPC_State(:,1),EMPC_State(:,4),'-','Color',[84 146 199]/255,'LineWidth',2.5);%EMPC实际系统控制力
hold on
F2=plot(MPC_State(:,1),MPC_State(:,4),':','Color',[207 116 93]/255,'LineWidth',2.5);%MPC系统控制力
hold on
F3=plot(EMPC_State(:,1),GetTractionForce(MPC_State(:,2).*3.6),'m','Color',[193 118 149]/255,'LineWidth',2.5);
hold on

F4=plot(EMPC_State(:,1),-GetMaxBrakeForce(MPC_State(:,2).*3.6),'c','Color',[138 99 167]/255,'LineWidth',2.5);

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
F6=plot(EMPC_State(:,1),zeros(1,NN),':','Color',[59 72 86]/255,'LineWidth',2.5);%分界线
hold off
xlim([start_pos/1000,end_pos/1000]);
ylim([-200,260]);
legend([F1,F2,F3,F4,F5],'Tube-EMPC轨迹','Tube-MPC轨迹','最大牵引力','最大制动力','分相')
title('控制力轨迹')
xlabel('位置(km)')
ylabel('控制力(kN)')
end