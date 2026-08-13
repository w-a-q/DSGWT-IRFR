clear; clc; close all;

%% ================== 1. 用户配置区 ==================

% 输入图片文件夹路径 (请替换为您实际的路径)
input_folder = 'G:\Academic\paper9\code\target\target1'; 

% 结果保存文件夹路径 
output_folder = 'G:\Academic\paper9\test\target\target1\target'; 

% 图片格式
img_fmt = '*.bmp'; 

% --- [关键] 第一帧目标的真实坐标 (用于计算 SNR) ---
% mt = 行 (Row/y), nt = 列 (Col/x)
mt = 133;  
nt = 109;  

% --- 固定的 lambda_T 参数 ---
lambda_T = 0.005; % 请在这里填入您想要固定的参数值

%% ================== 2. 数据加载 ==================
fprintf('Step 1: Loading all images from %s...\n', input_folder);
file_list = dir(fullfile(input_folder, img_fmt));
if isempty(file_list), file_list = dir(fullfile(input_folder, '*.png')); end
[~, idx] = sort_nat({file_list.name}); 
file_list = file_list(idx);

first_img = imread(fullfile(input_folder, file_list(1).name));
if size(first_img, 3) > 1, first_img = rgb2gray(first_img); end
[h, w] = size(first_img);
total_frames = length(file_list);

D_full = zeros(h, w, total_frames);
for k = 1 : total_frames
    img = imread(fullfile(input_folder, file_list(k).name));
    if size(img, 3) > 1, img = rgb2gray(img); end
    D_full(:, :, k) = im2double(img);
end
fprintf('Data loaded: %d frames. (Ready for Unified SGWT Processing)\n', total_frames);

%% ================== 3. 执行算法 (固定参数) ==================
fprintf('\nStep 2: Starting Processing with fixed lambda_T = %.3f...\n', lambda_T);

img_orig = D_full(:, :, 1); 

% [调用大一统图小波引擎]
solver_start = tic;
[B_final, T_final] = USGWT_IRFR_Solver(D_full, lambda_T); 
solver_time = toc(solver_start);   % 求解器耗时

fprintf('Solver finished in %.5f seconds (%.4f sec/frame).\n', solver_time, solver_time/total_frames);
% --- 评估第一帧的性能 ---
global_max_temp = max(T_final(:));
if global_max_temp == 0, global_max_temp = 1; end 

T_first_frame = T_final(:, :, 1) / global_max_temp;

current_snr = 0; current_ssim = 0; current_bsf = 0;
try
    % -------------------------------------------------------------
    % 保持您的计算评价指标函数原封不动 (前提是这些函数在您的MATLAB路径下)
    % -------------------------------------------------------------
    E = T_first_frame;
    img = img_orig;
    
    [ avg_data, current_snr, snr2 ] = jisuan_snr(E, mt, nt);
    current_bsf = BSF(E, img); 
    B_est = img - E; 
    current_ssim = SSIM(img, B_est);
catch
    fprintf('  [警告] 本帧指标计算失败，可能目标被完全抹平，或指标函数缺失。\n');
end

fprintf('  => 运行完毕! 当前指标: SNR = %.2f | SSIM = %.4f | BSF = %.4f\n', ...
        current_snr, current_ssim, current_bsf);

%% ================== 4. 结果保存 ==================
% fprintf('\nStep 3: Saving results...\n');
% if ~exist(output_folder, 'dir'), mkdir(output_folder); end
% bg_folder = fullfile(output_folder, 'Background');
% tg_folder = fullfile(output_folder, 'Target');
% if ~exist(bg_folder, 'dir'), mkdir(bg_folder); end
% if ~exist(tg_folder, 'dir'), mkdir(tg_folder); end
% 
% T_clean_all = zeros(size(T_final)); 
% global_max = max(T_final(:));
% if global_max == 0, global_max = 1; end 

% for k = 1 : total_frames
%     [~, name, ext] = fileparts(file_list(k).name);
%     imwrite(B_final(:, :, k), fullfile(bg_folder, [name, '_B.png']));
%     T_norm = T_final(:, :, k) / global_max; 
%     T_clean_all(:,:,k) =T_norm ; 
%     imwrite(mat2gray(T_norm), fullfile(tg_folder, [name, '_T.png']));
% end

%% ================== 5. 输出总结报告 ==================
fprintf('\n======================================================================\n');
fprintf('         大一统图小波双域稀疏框架运行报告 (USGWT-IRFR)\n');
fprintf('======================================================================\n');
fprintf('固定参数 lambda_T = %.3f\n', lambda_T);
fprintf('  > SNR:   %.2f \n', current_snr);
fprintf('  > SSIM:  %.4f \n', current_ssim);
fprintf('  > BSF:   %.4f \n', current_bsf);
fprintf('------------------------------------------------------\n');

figure(1);
subplot(1,2,1); imshow(img_orig); title('Original Input');
subplot(1,2,2); imshow(T_first_frame(:,:,1)); title(sprintf('Extracted Target (lambda=%.3f)', lambda_T));

fprintf('Mission Complete!\n');








