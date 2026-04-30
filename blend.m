pkg load image;
addpath(fullfile(pwd,'src'));

% ---------- PATHS ----------
A_path = fullfile('inputs','apple.jpeg');
B_path = fullfile('inputs','orange.jpeg');
out_dir = fullfile('outputs');
mkdir(out_dir);

% ---------- PARAMETERS ----------
nd = 5; sigma_pct_L = 0.01; sigma_pct_M = 0.05;
mask_orientation = 'vertical'; feather_px = [];

% im2double loads the image as [0, 1] of type double
A = im2double(imread(A_path));
disp(['Size of A: ', num2str(size(A))]);
B = im2double(imread(B_path));

% ---------- DIMENSION ALIGNMENT ----------
% Crop both images so each side is divisible by 2^nd, otherwise the
% downsampling chain produces non-matching pyramid levels.
[H,W,~] = size(A); pow = 2^nd;
H_adj = H - mod(H,pow); W_adj = W - mod(W,pow);
A = A(1:H_adj,1:W_adj,:); B = B(1:H_adj,1:W_adj,:);
H = H_adj; W = W_adj;

sigma_L = max(1, round(sigma_pct_L*min(H,W)));
sigma_M = max(1, round(sigma_pct_M*min(H,W)));

fd = filters_utils.filt_decim_1d(sigma_L); fi = filters_utils.filt_interp_1d(fd);
fd_mask = filters_utils.filt_decim_1d(sigma_M);

[MA,MB] = filters_utils.half_masks([H,W],mask_orientation,round(0.04*W));
MA = imfilter(MA, filters_utils.gauss2d_from_1d(fd_mask),'replicate');
MB = imfilter(MB, filters_utils.gauss2d_from_1d(fd_mask),'replicate');

[GA,LA] = pyramid_utils.build_pyramids_color(A, nd, fd, fi);
[GB,LB] = pyramid_utils.build_pyramids_color(B, nd, fd, fi);
GMA = pyramid_utils.gauss_pyr_gray(MA, nd, fd, fi);
GMB = pyramid_utils.gauss_pyr_gray(MB, nd, fd, fi);

% ---------- PYRAMID FUSION ----------
% Per Burt-Adelson: at every level, blend the two Laplacian pyramids using
% the Gaussian-blurred mask pyramid as a smooth weighting.
for k=1:nd
    LAB{k} = LA{k}.*repmat(GMA{k},[1,1,3]) + LB{k}.*repmat(GMB{k},[1,1,3]);
end

% Save Laplacian pyramids
save_pyramids(out_dir, LA, LB, LAB, nd);

AB = pyramid_utils.reconstruct_from_laplacian_color(LAB, fd, fi);

imwrite(AB, fullfile(out_dir,'blend_result.png'));

disp('Blending finished. Results are in outputs/.');
