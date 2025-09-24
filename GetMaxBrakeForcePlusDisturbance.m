function [ Force ] = GetMaxBrakeForcePlusDisturbance( v )
global M;
global g;
%计算列车最大电制动力（外包络）
%输入参数：
    %v 列车速度，单位：km/h
%输出参数：
    %Force 列车再生制动力 单位：KN
%% CRH380A
%CRH380A
% if v==0
%     Force=360;
% else
%     Force=(v>0 & v<=15).*(360)+(15<v & v<=16).*(172.*v-2220)+(16<v &v<=70).*(532)+(70<v & v<=120).*(-1.68.*v+649.6)+(120<v & v<=350).*(-0.6522.*v+526.3);
% end
%% CRH380B
% CRH380B综合制动
% if v==0
%     Force=360;
% else
%     Force=(v>=0 & v<=15).*(360)+(15<v & v<=16).*(172.*v-2220)+(16<v &v<=70).*(532)+(70<v & v<=120).*(-1.68.*v+649.6)+(120<v & v<=350).*(-0.6522.*v+526.3);
% end
% if isnan(Force)
%     Force=360;
% end

% CRH380B电制动
% if v==0
%     Force=0;
% else
%     Force=(v>=0 & v<=5).*(52.*v)+(5<v & v<=145).*(-0.227.*v+260)+(145<v &v<=350).*(33120./v);
% end
% if isnan(Force)
%     Force=260;
% end

% CRH380B减速度制动
if v==0
    Force=0.3735;
else
    Force=(v>=0 & v<=70).*(0.3735)+(70<v & v<=80).*(-0.00135.*v+0.468)+(80<v &v<=118).*(0.0009974.*v+0.2802)+(118<v & v<=350).*(-0.0009957.*v+0.5154);
end
Force=Force.*M;
if isnan(Force)
    Force=0.3735.*M;
end
%% 扰动-符合截断正态分布
mu = 0;    % 均值
sigma = 100; % 标准差
a = -7;    % 下限
b = 7;     % 上限
pd = makedist('Normal','mu',mu,'sigma',sigma);
rng('shuffle')
% 将随机数截断到指定区间
x_truncated = truncate(pd, a, b);
% 生成符合截断正态分布的随机数
W = random(x_truncated, 1, 1);
Force=Force+W;
%%
% CRH380B减速度制动-只要第一段和第四段
% if v==0
%     Force=0.3735;
% else
%     Force=(v>=0 & v<=142.5128).*(0.3735)+(142.5128<v & v<=350).*(-0.0009957.*v+0.5154);
% end
% Force=Force.*M;
% if isnan(Force)
%     Force=0.3735.*M;
% end
%% CR450
%CR450动检车综合制动
% if v==0
%     Force=360;
% else
%     Force=(v>0 & v<=5).*(256.392)+(5<v & v<=20).*(7.325.*v+218.4)+(20<v &v<=160).*(366.275)+(160<v & v<=240).*(-1.891.*v+637)+(240<v & v<=400).*(-0.682.*v+378.788);
% end

%CR450动检车电制动
%Force=(v>=0 & v<=2).*(0)+(2<v & v<=10).*(35.*v-70)+(10<v &v<=200).*(-0.2263.*v+282.263)+(200<v &v<=400).*(47400./v)


%CR450的减速度制动
% if v==0
%     Force=0.315;
% else
%     Force=(v>=0 & v<=10).*(0.0135.*v+0.315)+(10<v & v<=160).*(0.45)+(160<v &v<=240).*(-0.00213.*v+0.79)+(240<v & v<=450).*(-0.00079.*v+0.468571);
% end
% Force=Force.*M;
% if isnan(Force)
%     Force=0.315.*M;
% end

end