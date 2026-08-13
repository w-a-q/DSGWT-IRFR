% -------------------------------------------------------------------------
% 自然排序算法
% -------------------------------------------------------------------------
function [cs,index] = sort_nat(c)
    c = c(:);
    [~,n,m] = cellfun(@(c)fileparts(c),c,'uni',0);
    [~,index] = sort(str2double(n));
    if any(isnan(str2double(n))), [cs,index] = sort(lower(c)); else, cs = c(index); end
end