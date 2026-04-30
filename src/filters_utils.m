% filters_utils.m
classdef filters_utils
    methods (Static)
        function fd = filt_decim_1d(sigma)
            N=2*ceil(3*sigma)+1;x=-floor(N/2):floor(N/2);
            fd=exp(-(x.^2)/(2*sigma^2));fd=fd/sum(fd);
        end

        function fi = filt_interp_1d(fd)
            fi=2*fd;
        end

        function g2d = gauss2d_from_1d(fd)
            g2d=fd(:)*fd(:)';g2d=g2d/sum(g2d(:));
        end

        function low = gauss_downsample(im,fd)
            tmp=imfilter(im,fd,'replicate');tmp=imfilter(tmp,fd','replicate');
            low=tmp(1:2:end,1:2:end,:);
        end

        function up = gauss_upsample(im,fi,target)
            H=size(im,1);W=size(im,2);
            tmp=zeros(H*2,W*2,3);tmp(1:2:end,1:2:end,:)=im;
            up=imfilter(tmp,fi,'replicate');up=imfilter(up,fi','replicate');
            up=up(1:target(1),1:target(2),:);
        end

        function [MA,MB] = half_masks(sz,orient,f)
            H=sz(1);W=sz(2);MA=zeros(H,W);MB=zeros(H,W);
            if strcmp(orient, 'vertical')
                s=floor(W/2);MA(:,1:s)=1;MB(:,s+1:end)=1;
            else
                s=floor(H/2);MA(1:s,:)=1;MB(s+1:end,:)=1;
            end
        end
    end
end
