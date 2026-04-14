global Jd t Jw rA dJ Label01

dJ = round(get(Slider01, 'value'));

Jw = abs(Jd - t) <= dJ;

set(Label01, 'String', [int2str(t),' pm ',int2str(dJ)]);
axes(rA);   imshow(Jw,[]);  xlabel('Thresholded image');
impoint(rA, px, py);