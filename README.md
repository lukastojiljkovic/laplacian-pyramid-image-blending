# Multiresolution Image Blending with Laplacian Pyramids

A from-scratch implementation of the **Burt-Adelson multiresolution
spline** (1983) for image blending, demonstrated on the canonical
apple-orange example. The result is a single image where the apple
gradually morphs into the orange across the seam, with no visible
boundary because the blend happens band-by-band rather than as a
single hard cut.

The construction is:

1. Build Gaussian and Laplacian pyramids of both inputs $A$ and $B$.
2. Build a smooth blending mask and its Gaussian pyramid.
3. At every pyramid level, blend the two Laplacian images using the
   mask pyramid as a weight: $L_{AB}^{(k)} = L_A^{(k)} \cdot M_A^{(k)} + L_B^{(k)} \cdot M_B^{(k)}$.
4. Reconstruct the result by summing levels from coarse to fine.

The full write-up &mdash; theory, parameter discussion, and per-level
result figures &mdash; is in [`report.pdf`](report.pdf).

## Files

```
.
|-- blend.m                         # main entry point
|-- run.ps1                         # Windows launcher (Octave wrapper)
|-- src/
|   |-- filters_utils.m             # Gaussian filters, downsampling, half-masks
|   |-- pyramid_utils.m             # Gaussian and Laplacian pyramid construction
|   `-- save_pyramids.m             # writes per-level PNGs to outputs/intermediate/
|-- inputs/
|   |-- apple.jpeg
|   `-- orange.jpeg
+-- outputs/
    |-- blend_result.png            # final blended image
    `-- intermediate/
        |-- LA_level_{1..5}.png     # Laplacian levels of A
        |-- LB_level_{1..5}.png     # Laplacian levels of B
        `-- LAB_level_{1..5}.png    # blended Laplacian levels
```

## How to run

```bash
# Octave 10.3.0 with the image package
octave-cli --eval "blend"
```

Or in MATLAB / Octave:

```matlab
run('blend.m')
```

## Parameters

| Parameter | Value | Meaning |
|---|---|---|
| `nd` | 5 | number of pyramid levels |
| `sigma_pct_L` | 0.01 | Laplacian-filter sigma as a fraction of `min(H, W)` |
| `sigma_pct_M` | 0.05 | mask-blur sigma as a fraction of `min(H, W)` |
| `mask_orientation` | `'vertical'` | seam orientation |
| feather width | `~ 0.04 * W` | width of the smooth mask transition before its Gaussian blur |

## How the code is organised

* **`filters_utils`** &mdash; static-method class with the 1D Gaussian
  filter for the decimation step (`filt_decim_1d`), the matched
  interpolation filter (`filt_interp_1d`, twice the decimation
  filter to compensate for the zero-stuffed-upsample energy loss),
  the separable 2D Gaussian builder, and the
  `gauss_downsample` / `gauss_upsample` helpers used inside the
  pyramid routines.
* **`pyramid_utils`** &mdash; static-method class with three
  routines: `build_pyramids_color` (returns both the Gaussian and the
  Laplacian pyramid of a colour image), `gauss_pyr_gray` (Gaussian
  pyramid of a grayscale mask), and
  `reconstruct_from_laplacian_color` (sums Laplacian levels back into
  a colour image, coarse to fine).
* **`save_pyramids`** &mdash; writes every level of $L_A$, $L_B$, and
  $L_{AB}$ as PNGs into `outputs/intermediate/` for inspection.

## Reference

Burt, P. J., Adelson, E. H. *A Multiresolution Spline With Application
to Image Mosaics*. ACM Transactions on Graphics, 2(4), October 1983.
