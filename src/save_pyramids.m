% save_pyramids.m - function to save Laplacian pyramids
function save_pyramids(out_dir, LA, LB, LAB, nd)
    intermediate_dir = fullfile(out_dir, 'intermediate');
    mkdir(intermediate_dir);
    
    % Save Laplacian pyramids
    for k = 1:nd
        imwrite(LA{k}, fullfile(intermediate_dir, sprintf('LA_level_%d.png', k)));
        imwrite(LB{k}, fullfile(intermediate_dir, sprintf('LB_level_%d.png', k)));
        imwrite(LAB{k}, fullfile(intermediate_dir, sprintf('LAB_level_%d.png', k)));
    end
end