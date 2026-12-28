Welcome! 

Here are the MATLAB codes that is useful when analysing angle-resolved photoemission spectroscopy (ARPES) data.
I developed them with the help of ChatGPT, and some are based on my seniors' work (FixGridRemove_new) and Prof. Hugo Dil's group work (EDC/MDC fitting procedures).
The codes are designed for specific needs. For a comprehensive standard procedure, I would refer you to my colleague's code: Calvin-Phys.

If you already have your 2D data in MATLAB workplace (in struct structure, with .x, .y., value), you can view it with:
  figure;
  [X,Y] = meshgrid(data.x,data.y);
  pcolor(X,Y, data.value');
  shading interp;

Normally, one could do the following to make data look better and quantitively analyse the data:
1. Degrid: Removes periodic grid-like intensity artifacts originating from the electron detection system.
2. Despike: Removes random intensity artifacts.
3. Normalize: Normalizes data with intrinsic intensity profile of the electron detection system acquired on gold.
4. Flatten Fermi energy: Flattens sample Fermi energy (EF) according to gold reference data by fitting EF based on Fermi-Dirac distribution.
5. Fit: Fits data to get band (k,E) positions.
6. Smooth and 2nd derivative: Enables one to clearly show some features in the data.

To achieve these goals, codes below are developed.
In most cases, you just type the function name in MATLAB command line to open the corresponding GUIs.
For the FixGridRemove_new series, you need to type FixGridRemove_something (your_data_name) to run.

These codes are designed for 2D cut data:
1. _EDCfitgui.zip: Fits selected energy distribution curve (EDC) with pseudo-Voigt function to account for both resolution (Gaussian) and quasiparticle finite lifetime (Lorentzian), optionally deducts Shirley background and divides resolution convolved Fermi-Dirac distribution (RC-FDD).
2. _MDCfitgui.zip: Fits selected momentum distribution curve (MDC) with pseudo-Voigt function to account for both resolution (Gaussian) and quasiparticle finite lifetime (Lorentzian).
3. take_EDC_gui: Takes EDC and optionally fits with FDD.
4. flattenEF_2D_gui (flattenEF_2D_fermi_fit): Takes EDC and fits with FDD, applys the fit result to another data. Useful for flatten sample Fermi energy (EF) according to gold reference data.
5. despike2D_GUI: Removes intensity artifacts in user-selected regions.
6. FixGridRemove_new: Removes grid-like intensity artifacts.
7. take_EDC_MDC: Has three blocks inside: Taking EDC or MDC, plus normalizing with MDC. You need to input dataname in the code.
8. smooth_derivative_gui: Smooths data with different methods and does 2nd derivative.

These codes are designed for 3D map data:
1. flattenEF_arpes_gui (flattenEF_arpes_fermi_fit): Flattens map data based on EF fitting results.
2. FixGridRemove_new_map_new: Removes grid-like intensity artifacts for the map based on one cut's grid pattern.
3. take_EDC_MDC_frommap: Has four options inside: Taking EDC or MDC, and plotting in 2D stack or 3D waterfall manner. This is used to visualize band revolution with dosing/aging. You need to input dataname in the code.



