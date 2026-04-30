% pyramid_utils.m
classdef pyramid_utils
    methods (Static)
        function [G,L] = build_pyramids_color(img,nd,fd,fi)
            img=im2double(img);G{1}=img;
            for k=2:nd,G{k}=filters_utils.gauss_downsample(G{k-1},fd);end
            for k=1:nd-1,L{k}=G{k}-filters_utils.gauss_upsample(G{k+1},fi,size(G{k}));end
            L{nd}=G{nd};
        end

        function GP = gauss_pyr_gray(im,nd,fd,fi)
            im=im2double(im);GP{1}=im;
            for k=2:nd,GP{k}=filters_utils.gauss_downsample(GP{k-1},fd);end
        end

        function im = reconstruct_from_laplacian_color(L,fd,fi)
            nd=numel(L);im=L{nd};
            for k=nd-1:-1:1,im=filters_utils.gauss_upsample(im,fi,size(L{k}))+L{k};end
        end
    end
end
