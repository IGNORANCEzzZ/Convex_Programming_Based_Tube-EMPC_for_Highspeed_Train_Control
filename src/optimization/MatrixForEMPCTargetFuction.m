function [C,Q]=MatrixForEMPCTargetFuction(current_k,end_k,end_E,T_set,F0)
global NN;
global alpha_Re;
global step_s;
global Eta;
global predicted_step_size;
%x=[U;E;W;t;Z(s)]
%z(s)>=1/sqrt(2*E)
%% index的防护
if current_k<1
    current_k=1;
elseif current_k>NN-1
    current_k=NN-1;
end

if end_k<=current_k
    end_k=current_k+predicted_step_size;
end

if end_k<1
    end_k=1;
elseif end_k>NN
    end_k=NN;
end
%%
w_E_end=10000;
w_t_end=100;

% w_F0=1;
% w_F=2;
% w_E=0.5;

w_F0=1;
w_F=0.5;
w_E=1;

%% 填充矩阵
current_size=end_k-current_k+1;
C1=zeros(1,current_size);
C2=zeros(1,current_size);
C3=zeros(1,current_size);
C4=zeros(1,current_size);
C5=zeros(1,current_size);
C6=zeros(1,current_size);
%速度和时间的终端惩罚函数
Q=sparse(6*current_size,6*current_size);
Q(current_size*2,current_size*2)=1*w_E_end;
Q(current_size*4,current_size*4)=1*w_t_end; 

%控制力的增量的惩罚函数
for i=1:1:current_size
    C1(1,i)=w_E*alpha_Re*step_s*Eta;
    C3(1,i)=w_E*(1/Eta-alpha_Re*Eta)*step_s;
    if i<current_size
        Q(i,i)=2*w_F;
        Q(i,i+1)=-w_F;
        Q(i+1,i)=-w_F;
    else
        Q(i,i)=w_F;
    end
end
%
Q(1,1)=w_F0+w_F;
C1(1,1)=C1(1,1)-2*w_F0*F0;

%速度和时间的终端惩罚函数
C2(1,current_size)=C2(1,current_size)-2*w_E_end*end_E;
C4(1,current_size)=C4(1,current_size)-2*w_t_end*(T_set);

C=[C1 C2 C3 C4 C5 C6];
end