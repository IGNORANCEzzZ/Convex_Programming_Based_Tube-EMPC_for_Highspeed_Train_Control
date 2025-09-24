function [E_withRegen,E_withoutRe,T_real,T_sys,State]=ExtractResults(x,current_size,cur_pos)
%%
%E_withRegen,E_withoutRe:kwh
%T_real,T_sys:秒
%State：位置|速度|时间|力|真实时间|松弛变量z>1/v | 辅助变量W=max(Fe,0)
%x=[U;E;W;t;z(S);v(s))]
%%
global step_s;
global start_pos;
global end_pos;
global alpha_Re; %再生制动利用率
global Eta;%机车效率
E_withRegen=0;
E_withoutRe=0;
T_real=0;

[row,~]=size(x);
% if row~=current_size*5
%     disp('cplex optimization error !')
%     return
% end

%x=[Fe;E;W;t]
%% 空间域展开
s=zeros(1,current_size);
s(1,1)=cur_pos;
if start_pos<end_pos
    for i=1:1:current_size-1
        s(1,i+1)=s(1,i)+step_s;
    end
else
    for i=1:1:current_size-1
        s(1,i+1)=s(1,i)-step_s;
    end
end
%% 提取变量
Fe=zeros(1,current_size);
E=zeros(1,current_size);
W=zeros(1,current_size);
t=zeros(1,current_size);
t_real=zeros(1,current_size);

s_variables=zeros(1,current_size);
v=zeros(1,current_size);
for i=1:1:current_size
    Fe(1,i)=x(i,1);
    E(1,i)=x(i+current_size,1);
    v(1,i)=(2*E(1,i))^0.5;
    W(1,i)=x(i+current_size*2,1);
    t(1,i)=x(i+current_size*3,1);
    s_variables(1,i)=x(i+current_size*4,1);
%     v(1,i)=x(i+current_size*5,1);
    E_withRegen=(E_withRegen+max(0,Fe(1,i))/Eta+alpha_Re*Eta*min(Fe(1,i),0));
    E_withoutRe=(E_withoutRe+max(0,Fe(1,i))/Eta);
end
E_withRegen=E_withRegen*step_s/3600;
E_withoutRe=E_withoutRe*step_s/3600;
T_real=t(1);
t_real(1)=T_real;
for i=2:1:current_size
%     %第一种时间计算方式
%     if v(1,i-1)<0.0447 && v(1,i)>=0.0447
%         delta_t1=3*(1/v(1,i));
%     elseif v(1,i-1)>=0.0447
%         delta_t1=1/v(1,i-1);
%     else
%         sprintf('i1= %d',i)
%         delta_t1=1e8;
%     end
%     if v(1,i-1)>=0.0447 && v(1,i)<0.0447
%         delta_t2=3*(1/v(1,i-1));
%     elseif v(1,i)>=0.0447
%         delta_t2=1/v(1,i);
%     else
%         sprintf('i2= %d',i)
%         delta_t2=1e8;
%     end
%     T_real=T_real+0.5*step_s*(delta_t1+delta_t2);
%     t_real(i)=T_real;


% % 第二种时间计算方式
% T_real=T_real+2*step_s/(v(1,i-1)+v(1,i));
% t_real(i)=T_real;

% 第3种时间计算方式
T_real=T_real+0.5*step_s*(1/sqrt(2*E(1,i-1))+1/sqrt(2*E(1,i)));
t_real(i)=T_real;
end

%位置|速度|时间|力|真实时间|松弛变量z>1/v | 辅助变量W=max(Fe,0)|E
State=[s',v',t',Fe',t_real',s_variables',W',E'];
T_sys=t(end);
end