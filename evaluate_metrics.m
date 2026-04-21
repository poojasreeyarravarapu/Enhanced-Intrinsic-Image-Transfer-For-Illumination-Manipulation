function results = evaluate_metrics(original, enhanced)
% Enhancement 2: Quantitative Evaluation using PSNR and SSIM
% Compares the enhanced output against the original input
% Input:  original = source image (double)
%         enhanced = IIT output image (double)
% Output: results struct with psnr, ssim, contrast_ratio

    orig = im2double(original);
    enh  = im2double(enhanced);

    % --- PSNR ---
    mse = mean((orig(:) - enh(:)).^2);
    if mse < 1e-10
        results.psnr = 100; % virtually identical
    else
        results.psnr = 10 * log10(1 / mse);
    end

    % --- SSIM (channel-wise average for RGB) ---
    if size(orig, 3) == 3
        ssim_r = ssim(enh(:,:,1), orig(:,:,1));
        ssim_g = ssim(enh(:,:,2), orig(:,:,2));
        ssim_b = ssim(enh(:,:,3), orig(:,:,3));
        results.ssim = (ssim_r + ssim_g + ssim_b) / 3;
    else
        results.ssim = ssim(enh, orig);
    end

    % --- Contrast Ratio (std of luminance) ---
    orig_gray         = rgb2gray(orig);
    enh_gray          = rgb2gray(enh);
    results.contrast_ratio = std2(enh_gray) / (std2(orig_gray) + 1e-10);

    % --- Print results ---
    fprintf('\n===== Quantitative Evaluation =====\n');
    fprintf('PSNR           : %.4f dB\n',  results.psnr);
    fprintf('SSIM           : %.4f\n',     results.ssim);
    fprintf('Contrast Ratio : %.4f\n',     results.contrast_ratio);
    fprintf('===================================\n\n');

end