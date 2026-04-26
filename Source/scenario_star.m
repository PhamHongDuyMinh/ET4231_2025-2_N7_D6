function C = scenario_star()
% SCENARIO_STAR  Hình sao 5 node – node 0 (index 1) là hub
%        0
%      / | \  \
%     1  2  3  4
%         \  /
%         (link phụ 2-4)

    n = 5;
    C = inf(n);
    for i = 1:n, C(i,i) = 0; end

    C(1,2)=1; C(2,1)=1;
    C(1,3)=1; C(3,1)=1;
    C(1,4)=2; C(4,1)=2;
    C(1,5)=3; C(5,1)=3;
    C(3,5)=1; C(5,3)=1;   % link phụ
end
