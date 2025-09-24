function [F, G, nc] = Polyhedron2Matrix(X, U)
% 将定义在多面体上的约束条件转化为矩阵形式

% 获取 X 和 U 中约束变量的个数
nx = size(X.A,2);
nu = size(U.A,2);

% 将 X 和 U 中的 A 约束矩阵中的每个元素除以 b 约束矩阵中相应的元素
% 生成一个 nx × N 的矩阵 F_tmp 和一个 nu × M 的矩阵 G_tmp
F_tmp = X.A./repmat(X.b, 1, size(X.A)*[0; 1]);
G_tmp = U.A./repmat(U.b, 1, size(U.A)*[0; 1]);

% 如果 F_tmp 和 G_tmp 中没有元素，则将它们赋值为一个空矩阵
if numel(F_tmp)==0
    F_tmp = zeros(0, nx);
end
if numel(G_tmp)==0
    G_tmp = zeros(0, nu);
end

% 按照矩阵拼接的原则，生成一个 (nx+nu) × N 的矩阵 F 和一个 (nx+nu) × M 的矩阵 G
% nc 是 F 的行数，也就是约束条件的个数
F = [F_tmp; zeros(size(G_tmp,1), nx)];
G = [zeros(size(F_tmp,1), nu); G_tmp];
nc = size(F,1);

end