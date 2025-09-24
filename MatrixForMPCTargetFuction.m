function [C,Q]=MatrixForMPCTargetFuction(current_k,end_k,F0,E_ref,t_ref)
global NN;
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
qe=10;
qe_N=100;
qt=5;
qt_N=20;
r1=0.1;%平稳权重
r1_0=1;%第一个力和上个周期的力的变化权重
r2=0.0001;%能耗权重
%% 填充矩阵
current_size=end_k-current_k+1;
C1=zeros(1,current_size);
C2=zeros(1,current_size);
C3=zeros(1,current_size);
C4=zeros(1,current_size);
C5=zeros(1,current_size);

%速度和时间的终端惩罚函数
Q11=sparse(current_size,current_size);
Q22=sparse(current_size,current_size);
Q33=sparse(current_size,current_size);
Q44=sparse(current_size,current_size);
Q55=sparse(current_size,current_size);

%控制力的增量的惩罚函数
for i=1:1:current_size
    if i<current_size
        %和参考曲线之间的动能状态误差代价
        C2(1,i)=-2*qe*E_ref(i);
        Q22(i,i)=qe;

        %和参考曲线之间的时间状态误差代价
        C4(1,i)=-2*qt*t_ref(i);
        Q44(i,i)=qt;

        %平稳代价
        Q11(i,i)=2*r1;
        Q11(i,i+1)=-r1;
        Q11(i+1,i)=-r1;

        %能耗代价
        Q33(i,i)=r2;

    else
        Q11(i,i)=r1;
        
        %动能状态的终端代价
        C2(1,i)=-2*qe_N*E_ref(i);
        Q22(i,i)=qe_N;

        %时间状态的终端代价
        C4(1,i)=-2*qt_N*t_ref(i);
        Q44(i,i)=qt_N;
    end
end
%第一个力和前一个控制周期的最后一个力之间的变化率
Q11(1,1)=r1+r1_0;
C1(1,1)=-2*r1_0*F0;

C=[C1 C2 C3 C4 C5];
Q=blkdiag(Q11,Q22,Q33,Q44,Q55);
end
