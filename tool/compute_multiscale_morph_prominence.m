% -------------------------------------------------------------------------
% 形态学局部突出度 (MMLP)
% -------------------------------------------------------------------------
function P_final = compute_multiscale_morph_prominence(X)
    [h, w, frames] = size(X);
    P_final = zeros(h, w, frames);
    scales = [3, 5, 7]; 
    Local_Max = max(X, 0);
    
    for s = scales
        kernel = ones(s);
        kernel(2:s-1, 2:s-1) = 0; 
        P_s = zeros(h, w, frames);
        for k = 1:frames
            Local_Env = imdilate(Local_Max(:,:,k), strel('arbitrary', kernel));
            P_s(:,:,k) = max(Local_Max(:,:,k) - Local_Env, 0); 
        end
        P_final = P_final + P_s;
    end
    P_final = P_final / length(scales); 
end