function [RPI,K,Z_Matrix,K_Matrix,KZ_robust_Matrix]=Cal_myRPI(StepNum,current_k,end_k,E_init,current_error)
%这个不变集加了偏置
global Y;%回转质量系数
global M;
global basic_a
global basic_b;
global basic_c
global g;
global step_s;

current_size=end_k-current_k+1;
if StepNum>current_size-1
    StepNum=current_size-1;
end

%初值
[FE_init,FE_diff_init]=NLFun1(E_init);
[FE2_init,FE2_diff_init]=NLFun2(E_init);

Dk=0.5*step_s*FE2_diff_init(1:StepNum);
maxNum=max(abs(Dk));
W_vertex=[-45.5*step_s/(M*(1+Y)),-45.5*step_s/(M*(1+Y))*maxNum;-45.5*step_s/(M*(1+Y)),45.5*step_s/(M*(1+Y))*maxNum;45.5*step_s/(M*(1+Y)),-45.5*step_s/(M*(1+Y))*maxNum;45.5*step_s/(M*(1+Y)),45.5*step_s/(M*(1+Y))*maxNum];
W = Polyhedron(W_vertex);

ak=1-step_s*(2*basic_c*g*10^-3+basic_b*g*10^-3*FE_diff_init)/(1+Y);
bk=step_s/(M*(1+Y));

dk=0.5*step_s*FE2_diff_init;
ek=0.5*step_s*(FE2_init-FE2_diff_init.*E_init);

K=cell(1,StepNum);
K_Matrix=zeros(StepNum,2);

RPI=cell(1,StepNum);
Z_Matrix=zeros(2,2,StepNum);

% A_cl=1;
% Z=current_error;
% RPI{1,1}=Z;

KZ_robust=cell(1,StepNum);
KZ_robust_Matrix=zeros(2,StepNum);

%% 我觉得在线可达集的可达范围只需要超出控制域的范围
%Z(0|k)=e(0|k)%由于(0|k)已知，所以这个并不施加在约束上
%Z(1|k)=W+(A(k)+B(k)K(k))*e(0|k)
%Z(2|k)=W+(A(k+1)+B(k+1)K(k+1))*W+(A(k+1)+B(k+1)K(k+1))*(A(k)+B(k)K(k))*e(0|k)
%Z={Z(0|k),Z(1|k),Z(2|k),....}

%U(0|k)=U(0|k)-k(0|k)*Z(0|k)
%U(1|k)=U(1|k)-k(1|k)*Z(1|k)
%U(2|k)=U(2|k)-k(2|k)*Z(2|k)


for i=1:1:StepNum
    A=[ak(i) 0;dk(i)+dk(min(i+1,current_size))*ak(i) 1];
    B=[bk;dk(min(i+1,current_size))*bk];
    [k_tmp, P] = dlqr(A, B, [10 0;0 0.1], 10);
    k=-k_tmp;

    K_Matrix(i,:)=k;
    K{i}=k;
    %     disp(eig(A+B*k));
    if i==1
        Z=current_error;
        Z2=[0;0];
    else
        A_cl=(A+B*k);
        Z=A_cl*Z+W;
        Z2=A_cl*Z2+W;
    end
    if i>1
        figure()
        plot(Z,'Color','r')
        hold on
        plot(Z2,'Color','b')
   
        hold off
    end
    %在线可达集
    RPI{1,i}=Z;
    if i==1
        %Z_Matrix第一个都是0的意思就是下面说的由于(0|k)已知，所以这个并不施加在约束上
        Z_Matrix(1,1,1)=0;
        Z_Matrix(2,1,1)=0;
        Z_Matrix(1,2,1)=0;
        Z_Matrix(2,2,1)=0;
    else
        Z_Matrix(1,1,i)=max(Z.V(:,1));
        Z_Matrix(2,1,i)=min(Z.V(:,1));
        Z_Matrix(1,2,i)=max(Z.V(:,2));
        Z_Matrix(2,2,i)=min(Z.V(:,2));
    end

    if i==1
        KZ_robust_Matrix(1,i)=max(0,(k)*current_error);
        KZ_robust_Matrix(2,i)=-min(0,(k)*current_error);
    else
        KZ_robust{i}=(k)*RPI{1,i};
        KZ_robust_Matrix(1,i)=KZ_robust{i}.b(1,1);
        KZ_robust_Matrix(2,i)=KZ_robust{i}.b(2,1);
    end

end

end