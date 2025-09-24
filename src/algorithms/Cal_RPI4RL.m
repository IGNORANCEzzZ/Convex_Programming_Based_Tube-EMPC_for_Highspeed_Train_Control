function [RPI,Z_Matrix,KZ_robust_Matrix]=Cal_RPI4RL(StepNum,current_k,end_k,E_init,current_error,Current_Action)
global Y;%回转质量系数
global M;
global step_s;
global basic_a
global basic_b;
global basic_c
global g;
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

RPI=cell(1,StepNum+1);
Z_Matrix=zeros(2,2,StepNum+1);

A_cl=1;
Z=W;

RPI{1,1}=W;
Z_Matrix(1,1,1)=max(Z.V(:,1));
Z_Matrix(2,1,1)=min(Z.V(:,1));
Z_Matrix(1,2,1)=max(Z.V(:,2));
Z_Matrix(2,2,1)=min(Z.V(:,2));

KZ_robust=cell(1,StepNum);
KZ_robust_Matrix=zeros(2,StepNum);
%Z=W+(A+BK)W+(A+BK)^2*W
%kZ={}
for i=1:1:StepNum
    A=[ak(max(2,i)) 0;dk(max(2,i))+dk(min(i+1,current_size))*ak(max(i,2)) 1];
    B=[bk;dk(min(i+1,current_size))*bk];
    k=Current_Action;
    %     disp(eig(A+B*k));
    A_cl=A_cl*(A+B*k);
    Z=Z+A_cl*W;

    %在线可达集
    RPI{1,i+1}=Z;
    Z_Matrix(1,1,i+1)=max(Z.V(:,1));
    Z_Matrix(2,1,i+1)=min(Z.V(:,1));
    Z_Matrix(1,2,i+1)=max(Z.V(:,2));
    Z_Matrix(2,2,i+1)=min(Z.V(:,2));

        if i==1
            KZ_robust_Matrix(1,i)=max(0,(k)*current_error);
            KZ_robust_Matrix(2,i)=-min(0,(k)*current_error);
        else
            KZ_robust{1,i}=(k)*RPI{1,i};
 
            [r1,c1]=size(KZ_robust{1,i}.b);
            if r1<2
                KZ_robust_Matrix(1,i)=0;
                KZ_robust_Matrix(2,i)=0;
            else
                KZ_robust_Matrix(1,i)=KZ_robust{1,i}.b(1,1);
                KZ_robust_Matrix(2,i)=KZ_robust{1,i}.b(2,1);
            end
        end


end

end