function filter_mode = adaptive_filter_select(I)
% Enhancement 1: Adaptive Filter Selection
% Automatically selects Gaussian Filter (gf) or Bilateral Filter (bf)
% based on the noise level of the input image.
% Input:  I = input image (double, RGB)
% Output: filter_mode = 'gf' or 'bf'

    gray = rgb2gray(I);

    % Estimate noise using Laplacian variance
    laplacian_kernel = fspecial('laplacian');
    noise_map        = imfilter(gray, laplacian_kernel);
    noise_level      = var(noise_map(:));

    threshold = 0.002; % Empirically tuned threshold

    if noise_level > threshold
        filter_mode = 'bf';
        fprintf('Adaptive Filter: High noise detected (%.6f) --> Using Bilateral Filter (bf)\n', noise_level);
    else
        filter_mode = 'gf';
        fprintf('Adaptive Filter: Low noise detected (%.6f) --> Using Gaussian Filter (gf)\n', noise_level);
    end

end