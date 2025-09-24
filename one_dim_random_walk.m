function [position, reward, done] = one_dim_random_walk(action)
% action: 1表示向右移动，-1表示向左移动

persistent position0
if isempty(position0)
    position0 = 0; % 初始化位置
end

if rand() > 0.5
    position0 = position0 + action; % 更新位置
else
    position0 = position0 - action;
end
position=position0;
reward = position; % 奖励等于当前位置
done = false;
if abs(position) >= 10
    done = true; % 结束条件
end