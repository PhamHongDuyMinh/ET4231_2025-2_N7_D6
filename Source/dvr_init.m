function [DV, NH] = dvr_init(C)
% DVR_INIT  Khởi tạo bảng Distance Vector và Next-Hop từ ma trận chi phí.
%
%   [DV, NH] = dvr_init(C)
%
%   Input:
%     C   – ma trận chi phí n×n (Inf = không có link trực tiếp)
%           C(i,i) = 0, C(i,j) = C(j,i) > 0
%
%   Output:
%     DV  – ma trận n×n, DV(i,j) = ước lượng chi phí tốt nhất
%            từ router i đến router j (chỉ biết về link trực tiếp lúc đầu)
%     NH  – ma trận n×n, NH(i,j) = next-hop để từ i đến j
%            (0 = không có đường, i = chính nó)
%
%   Lý do thiết kế:
%     - DV ban đầu = ma trận C: mỗi router chỉ biết láng giềng trực tiếp.
%     - NH(i,j) = j nếu có link trực tiếp (hop đầu chính là đích).
%     - Các đích không có link trực tiếp: DV=Inf, NH=0.

    n = size(C, 1);

    % Sao chép ma trận chi phí làm DV ban đầu
    DV = C;

    % Khởi tạo next-hop
    NH = zeros(n);

    for i = 1:n
        NH(i,i) = i;                    % đến chính mình
        for j = 1:n
            if i ~= j && C(i,j) < Inf
                NH(i,j) = j;            % láng giềng trực tiếp: hop đầu = j
            end
        end
    end
end
