function C = scenario_mesh5()
% SCENARIO_MESH5  Partial mesh 5 node
%   0─(2)─1─(3)─2
%   |              \
%  (4)            (1)
%   |              /
%   3─(5)─4────────

    n = 5;
    C = inf(n);
    for i = 1:n, C(i,i) = 0; end

    % Thêm link thủ công (không dùng nested function cho tương thích)
    C(1,2)=2;  C(2,1)=2;
    C(2,3)=3;  C(3,2)=3;
    C(3,5)=1;  C(5,3)=1;
    C(5,4)=5;  C(4,5)=5;
    C(4,1)=4;  C(1,4)=4;
    C(1,5)=10; C(5,1)=10;   % link đắt, ít dùng
    C(2,4)=7;  C(4,2)=7;
end
