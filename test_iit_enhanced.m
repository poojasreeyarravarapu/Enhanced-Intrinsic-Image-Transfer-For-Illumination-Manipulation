% =========================================================
% test_IIT_enhanced.m
% Enhanced Intrinsic Image Transfer
% Enhancements:
%   1. Adaptive Filter Selection (auto GF vs BF)
%   2. Quantitative Evaluation (PSNR + SSIM)
%   3. Multi-Scale IIT (two-scale fusion for better edges)
% =========================================================

clc
clear
close all

%% --- Load images ---
S = im2double(imread('./imgs/swan_src.png'));
C = im2double(imread('./imgs/swan_clahe.png'));
S = max(0, min(1, S));
C = max(0, min(1, C));

fprintf('Image loaded successfully.\n');
fprintf('Image size: %d x %d x %d\n', size(S,1), size(S,2), size(S,3));

%% --- ENHANCEMENT 1: Adaptive Filter Selection ---
fprintf('\n--- Enhancement 1: Adaptive Filter Selection ---\n');
auto_filter = adaptive_filter_select(S);

%% --- Base parameters ---
para.logarithm      = 1;
para.color_transfer = 0;
para.bias           = 1/255;
para.scale          = 1.0;
para.color_space    = 'rgb';
para.color_exemplar = 'original';
para.filter.k1      = 49;
para.filter.delta_s = 2.0;
para.filter.delta_r = 0.2;
para.filter.mode    = auto_filter; % <-- Enhancement 1 applied here
para.LLE.tol        = 1e-5;
para.LLE.k2         = 49;
para.alpha          = 0.9;
para.beta           = 100;
para.gamma          = 0.1;

%% --- Run original IIT (Scale 1: full resolution) ---
fprintf('\n--- Running IIT at full resolution (Scale 1) ---\n');
T_full = IntrinsicImageTransfer(S, C, para);
T_full = max(0, min(1, T_full));

%% --- ENHANCEMENT 3: Multi-Scale IIT ---
fprintf('\n--- Enhancement 3: Multi-Scale IIT (Scale 2: half resolution) ---\n');

scale_factor = 0.5;
S_small = imresize(S, scale_factor);
C_small = imresize(C, scale_factor);
S_small = max(0, min(1, S_small));
C_small = max(0, min(1, C_small));

% Run IIT on smaller scale
T_small = IntrinsicImageTransfer(S_small, C_small, para);
T_small = max(0, min(1, T_small));

% Upsample small result back to original size
T_small_up = imresize(T_small, [size(S,1), size(S,2)]);
T_small_up = max(0, min(1, T_small_up));

% Fuse full-res and half-res results
% Full-res keeps fine detail, half-res contributes better global illumination
fusion_weight = 0.65; % weight for full resolution result
T_multiscale  = fusion_weight * T_full + (1 - fusion_weight) * T_small_up;
T_multiscale  = max(0, min(1, T_multiscale));

fprintf('Multi-scale fusion complete (weight full=%.2f, weight half=%.2f)\n', ...
    fusion_weight, 1-fusion_weight);

%% --- ENHANCEMENT 2: Quantitative Evaluation ---
fprintf('\n--- Enhancement 2: Quantitative Metrics ---\n');

fprintf('\n[Original IIT vs Source]:\n');
metrics_original = evaluate_metrics(S, T_full);

fprintf('\n[Multi-Scale IIT vs Source]:\n');
metrics_multiscale = evaluate_metrics(S, T_multiscale);

% Print comparison table
fprintf('\n========== COMPARISON TABLE ==========\n');
fprintf('%-25s %-12s %-12s\n', 'Metric', 'Original IIT', 'Enhanced IIT');
fprintf('%-25s %-12.4f %-12.4f\n', 'PSNR (dB)',        metrics_original.psnr,           metrics_multiscale.psnr);
fprintf('%-25s %-12.4f %-12.4f\n', 'SSIM',             metrics_original.ssim,           metrics_multiscale.ssim);
fprintf('%-25s %-12.4f %-12.4f\n', 'Contrast Ratio',   metrics_original.contrast_ratio, metrics_multiscale.contrast_ratio);
fprintf('======================================\n');

%% --- Display Results ---
figure('Name', 'Enhanced IIT Results', 'NumberTitle', 'off');

subplot(1,4,1), imshow(S),            title('Input (Source)');
subplot(1,4,2), imshow(C),            title('Exemplar (CLAHE)');
subplot(1,4,3), imshow(T_full),       title(['IIT + ' upper(auto_filter)]);
subplot(1,4,4), imshow(T_multiscale), title('Multi-Scale IIT (Ours)');

sgtitle('Enhanced Intrinsic Image Transfer — All 3 Enhancements');

%% --- Save output images ---
imwrite(T_full,       './imgs/output_IIT_original.png');
imwrite(T_multiscale, './imgs/output_IIT_multiscale.png');
fprintf('\nOutput images saved to ./imgs/ folder.\n');
fprintf('Done!\n');