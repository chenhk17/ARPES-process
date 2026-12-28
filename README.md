Hello! Here are the MATLAB codes that is useful when analysing angle-resolved photoemission spectroscopy (ARPES) data.
I developed them with the help of my seniors and AI. 
The codes are designed for specific needs. For a comprehensive standard procedure, I would refer you to my colleague's code: Calvin-Phys.

If you already have your 2D data in MATLAB workplace (in struct structure, with .x, .y., value), you can view it with:
  figure;
  [X,Y] = meshgrid(data.x,data.y);
  pcolor(X,Y, data.value');
  shading interp;
  
The code in _EDCfitgui.zip, _MDCfitgui.zip, ......, are designed for 2D data; while ...... are for 3D ARPES map data.
