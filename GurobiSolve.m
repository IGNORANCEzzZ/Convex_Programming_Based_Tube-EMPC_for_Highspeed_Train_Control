function [value,var,result]=GurobiSolve(current_k,end_k,current_E,current_t,end_E,T_sect,E_init,TrustRegion,F0,delta_t_L,delta_t_U,delta_E,KZ_robust_Matrix,Z_Matrix)
%% Gurobi
% [FE_init,FE_diff_init]=NLFun1(E_init);
% FE_diff_init(1)=0;
% FE_diff_init(end)=0;
% [FE2_init,FE2_diff_init]=NLFun2(E_init);
% while(1)
%     [C,Q]=MatrixForTargetFuction(current_k,end_k,end_E,T_sect,F0);
%     [Aeq,beq]=MatrixForEquation(current_k,current_E,current_t,end_k,E_init,FE_init,FE_diff_init,FE2_init,FE2_diff_init);
%     [A,b]=MatrixForInequation(current_k,end_k,E_init,FE_init,FE_diff_init,FE2_init,FE2_diff_init,F0,current_t,T_sect,delta_t_L,delta_t_U);
% %     [A,b]=TransferInequality(current_k,end_k,E_init,FE_init,FE_diff_init,FE2_init,FE2_diff_init,F0,current_t,T_sect,delta_t_U,U_robust_Matrix);
%     [lb,ub]=MatrixForBoundaryConstraints(current_k,end_k,end_E,T_sect,E_init,TrustRegion,delta_t_L,delta_E);
%     clear model;
%     %Model
%     model.A=sparse([A;Aeq]);
%     model.rhs=[full(b);full(beq)];
%     model.obj=C;
%     model.Q=Q;
%     model.lb=full(lb);
%     model.ub=full(ub);
%     model.sense = [repmat('<', size(A,1),1); repmat('=', size(Aeq,1),1)]; % 约束感知，<=,=,还是>=
%     model.vtype = 'C'; % 变量类型
%     model.modelsense = 'min'; % 目标函数类型
% 
%     current_size=end_k-current_k+1;
%     Qc=sparse(current_size*6,current_size*6);
%     Qc2=sparse(current_size*6,current_size*6);
%     q=sparse(current_size*6,1);
%     for i=1:1:current_size
%         model.quadcon(i).Qc=Qc;
%         model.quadcon(i).Qc(current_size*5+i,current_size*5+i)=1;
%         model.quadcon(i).q=q;
%         model.quadcon(i).q(current_size+i,1)=-2;
%         model.quadcon(i).rhs=0;
%         model.quadcon(i).sense='=';
% 
%         model.quadcon(current_size+i).Qc=Qc2;
%         model.quadcon(current_size+i).Qc(4*current_size+i,5*current_size+i)=1;
%         model.quadcon(current_size+i).q=q;
%         model.quadcon(current_size+i).rhs=1;
%         model.quadcon(current_size+i).sense='>';
%     end
% 
%     %Paramters
%     params.OutputFlag=0;
%     params.NumericFocus=0;
%     params.LogFile = 'gurobi.log';
% 
%     % Set the NonConvex parameter to 2
%     params.NonConvex = 2;
% 
%     %求解
%     result = gurobi(model,params); % 执行优化过程
%     disp(result.status)
%     break;
% 
% end
% x=result.x;
% value=result.objval;
% disp('value= ')
% disp(value)

%% 直接调用Mosek——失败
% [FE_init,FE_diff_init]=NLFun1(E_init);
% FE_diff_init(1)=0;
% FE_diff_init(end)=0;
% [FE2_init,FE2_diff_init]=NLFun2(E_init);
% [C,Q]=MatrixForTargetFuction(current_k,end_k,end_E,T_sect,F0);
% [Aeq,beq]=MatrixForEquation(current_k,current_E,current_t,end_k,E_init,FE_init,FE_diff_init,FE2_init,FE2_diff_init);
% [A,b]=MatrixForInequation(current_k,end_k,E_init,FE_init,FE_diff_init,FE2_init,FE2_diff_init,F0,current_t,T_sect,delta_t_L,delta_t_U);
% %     [A,b]=TransferInequality(current_k,end_k,E_init,FE_init,FE_diff_init,FE2_init,FE2_diff_init,F0,current_t,T_sect,delta_t_U,U_robust_Matrix);
% [lb,ub]=MatrixForBoundaryConstraints(current_k,end_k,end_E,T_sect,E_init,TrustRegion,delta_t_L,delta_E);
% current_size=end_k-current_k+1;
% A1=sparse(6*current_size,current_size*6);
% A2=sparse(6*current_size,current_size*6);
% i=1:1:current_size;
% A1(current_size+i,current_size+i)=-2;
% 
% [row_eq,col_eq]=size(Aeq);
% [row,col]=size(A);
% [row1,col1]=size(A1);
% [row2,col2]=size(A2);
% 
% clear prob;
% prob.c=C';
% prob.a=[Aeq;A;A1;A2];
% 
% 
% prob.blc=[beq;-1e12*ones(row,1);-1e-5*ones(row1,1);ones(row2,1)];
% prob.buc=[beq;b;1e-5*ones(row1,1);1e12*ones(row2,1)];
% prob.blx=lb;
% prob.bux=ub;
% [row_a,col_a]=size(prob.a);
% 
% prob.qcsubk=[1:1:row_a]';
% prob.qcsubi=ones(row_a,1);
% prob.qcsubi(row_eq+row+current_size*5+1:row_eq+row+current_size*6)=current_size*5+1:current_size*6;
% prob.qcsubj=ones(row_a,1);
% prob.qcsubj(row_eq+row+current_size*5+1:row_eq+row+current_size*6)=current_size*5+1:current_size*6;
% prob.qcval=zeros(row_a,1);
% prob.qcval(row_eq+row+current_size*5+1:row_eq+row+current_size*6)=2;
% 
% prob.qcsubi(row_eq+row+row1+1:row_eq+row+row1+current_size)=current_size*4+1:1:current_size*5;
% prob.qcsubj(row_eq+row+row1+1:row_eq+row+row1+current_size)=current_size*5+1:1:current_size*6;
% prob.qcval(row_eq+row+row1+1:row_eq+row+row1+current_size)=1;
% [r,res]     = mosekopt('minimize',prob);
% x=res.sol.itr.xx;
% value=x'*Q*x+C*x;
% result=1;
%% CVX 求解器

clear FE_init FE_diff_init FE2_init FE2_init C Q Aeq beq A b lb ub

[FE_init,FE_diff_init]=NLFun1(E_init);
[FE2_init,FE2_diff_init]=NLFun2(E_init);

[C,Q]=MatrixForEMPCTargetFuction(current_k,end_k,end_E,T_sect,F0);
[Aeq,beq]=MatrixForEMPCEquation(current_k,current_E,current_t,end_k,E_init,FE_init,FE_diff_init,FE2_init,FE2_diff_init);
[A,b]=MatrixForEMPCInequation(current_k,end_k,E_init,FE_init,FE_diff_init,FE2_init,FE2_diff_init,F0,current_t,T_sect,delta_t_L,delta_t_U,KZ_robust_Matrix,Z_Matrix);
%     [A,b]=TransferInequality(current_k,end_k,E_init,FE_init,FE_diff_init,FE2_init,FE2_diff_init,F0,current_t,T_sect,delta_t_U,U_robust_Matrix);
[lb,ub]=MatrixForEMPCBoundaryConstraints(current_k,end_k,end_E,T_sect,E_init,TrustRegion,delta_t_L,delta_E,Z_Matrix);
current_size=(end_k-current_k+1);
total_size=6*current_size;
%x=[U;E;W;t;z(S);v(s))]
cvx_solver Mosek_3
cvx_begin quiet
    variables x(total_size)
    minimize(C*x+x'*Q*x)
    subject to
        Aeq*x==beq;
        A*x<=b;
        x>=lb;
        x<=ub;
        i=1:1:current_size;
        %2E>=V^2
        2*x(current_size+i) >= pow_p(x(5*current_size+i),2);
        %Z(S)>=1/V(S)
        x(4*current_size+i) >= inv_pos(pow_p(x(5*current_size+i),1));
cvx_end
% 获取求解器输出
value=cvx_optval;
var=x;
result=C*x+x'*Q*x;
end