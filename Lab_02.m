%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% MEDICAL IMAGE ANALYSIS LAB
%%
%%      Exercise #2. Thresholding
%%
%% Pawe³ Badura 2020 (2009)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Initiation
clc;    clear;  close all;      scrsz=get(0,'ScreenSize');  scrsz=round([1 1 1 0.88].*scrsz+[0 0.05*scrsz(4) 0 0]);
lplikow=10;     lsekcji=3*lplikow;

%%%%%%%%     SECTION NUMBER    %%%%%%%%
sectionNum = 1;
%%%%%%%%     TASK NUMBER       %%%%%%%%
task = 5;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Input data
nrpliku=mod(sectionNum,lplikow);  if (nrpliku==0)     nrpliku=lplikow;    end
if (nrpliku<10)     sciezkain=['0',int2str(nrpliku),'.mat'];
else                sciezkain=[int2str(nrpliku),'.mat'];
end
load(sciezkain);
[w,k]=size(J);                              % w x k - rozmiary obrazu J
Jmin=min(min(J));    Jmax=max(max(J));      % skrajne wartoœci intensywnoœci w J

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%  Task #1. Binary Thresholding                                   %%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if (task==1)

%%%%%%%%    TO BE MODIFIED     %%%%%%%%
% Threshold
    t = 60;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    Jw=zeros(w,k);

%%%%%%%%    TO BE COMPLETED    %%%%%%%%
Jw(J>t)=1;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Display
    subplot(2,2,1), imshow(J);  xlabel('Input image'); 
    subplot(2,2,[2 4]), imshow(Jw,[]);  xlabel('Thresholded image');
    subplot(2,2,3),   imhist(J);    hold on;    bar(t,w*k,'r');     
    set(gcf,'Position',scrsz);
end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%  Task #2. Multiclass Thresholding                             %%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if (task==2)
    
%%%%%%%%    TO BE MODIFIED     %%%%%%%%
% Thresholds
    t=round([   14;
                62;
                130]);
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    Jw=zeros(w,k);
    for i=1:size(t,1)
        Jw(J>t(i))=i;
    end
% Display
    subplot(2,2,1), imshow(J);  xlabel('Input image'); 
    subplot(2,2,[2 4]), imshow(Jw,[]);  xlabel('Thresholded image');
    subplot(2,2,3),   imhist(J);    hold on;   for i=1:size(t,1)   bar(t(i),w*k,'r');  end
    set(gcf,'Position',scrsz);
end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%  Task #2.5. Multiclass Thresholding - part 2.5                  %%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if (task==2.5)
    global Jd t Jw lA rA dJ px py Label01

    Jw=zeros(w,k);
    py = round(w/2);
    px = round(k/2);
    Jd = double(J);
    t = Jd(py, px);
    dJ = 0;

% Display
    fH = figure(1);
    Slider01 = uicontrol('Style', 'slider',...
            'Min', 0,...
            'Max',256,...
            'Value', dJ,...
            'SliderStep', [1/256, 10/256],...
            'Units', 'normalized',...
            'Position', [0.49 0.2 0.02 0.6],...
            'Callback', 'Fun_Slider01_Callback');
    Label01 = uicontrol('Style', 'text',...
            'String', [int2str(t),' pm ',int2str(dJ)],...
            'FontSize', 14,...
            'Units', 'normalized',...
            'HorizontalAlignment', 'center',...
            'BackgroundColor', get(gcf, 'Color'),...
            'Position', [0.46 0.83 0.08 0.04]);
    set(gcf, 'WindowButtonDownFcn', 'Fun_lA_Callback');
    lA = subplot(1,2,1,...
                'ButtonDownFcn', 'Fun_lA_Callback');
%     hold on;
    imshow(Jd,[]);  xlabel('Input image'); 
    impoint(lA, px, py);
    rA = subplot(1,2,2);
    imshow(Jw,[]);  xlabel('Thresholded image');
    impoint(rA, px, py);
    set(gcf,'Position',scrsz);
end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%  Task #3. Global Thresholding - Iterative Approach              %%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if (task==3)
% Otsu threshold
    tOtsu=graythresh(J);
    disp(['Threshold determined by Otsu method:       ',int2str((Jmax-Jmin)*tOtsu)]);
% Initial threshold
    told=round(0.5*Jmin+0.5*Jmax);
    Jw=uint8(zeros(w,k));
% Iteration #0
    subplot(2,2,1), imshow(J);  xlabel('Input image');
    subplot(2,2,4), imshow(Jw,[]);  xlabel('Iterative method');
    subplot(2,2,2), imshow(im2bw(J,tOtsu));  xlabel('Otsu method');
    subplot(2,2,3),   imhist(J);    hold on;   bar((Jmax-Jmin)*tOtsu,w*k,'g');  bar(told,w*k,'r');
    set(gcf,'Position',scrsz);
    pause(1);
% Main loop
    for i=1:1000
        Jw(J>told)=1;
        tb =sum(sum(   Jw .*J))/nnz(  Jw);
        tcz=sum(sum((1-Jw).*J))/nnz(1-Jw);
        tnew=round(0.5*tcz+0.5*tb);
        info=['Iteration ',int2str(i),'    told = ',int2str(told),'    tnew = ',int2str(tnew)];  disp(info);
% Display
        subplot(2,2,1), imshow(J);  xlabel('Input image');
        subplot(2,2,4), imshow(Jw,[]);  xlabel('Iterative method');
        subplot(2,2,2), imshow(im2bw(J,tOtsu));  xlabel('Otsu method');
        subplot(2,2,3),   imhist(J);    hold on;   bar((Jmax-Jmin)*tOtsu,w*k,'g');  bar(tnew,w*k,'r');
        set(gcf,'Position',scrsz);
% Stop condition
        if (tnew==told)     break;  end
        told=tnew;
        pause(1);
    end
    disp(['Threshold determined by the iterative method: ',int2str(tnew)]);
end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%  Task #4. Local Thresholding - Bernsen Method                   %%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if (task==4)

%%%%%%%%    TO BE MODIFIED     %%%%%%%%
    r=30;           % patch size
    l=25;           % minimum contrast
    mode=1;      % image mode
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    uzupelnianie=true;
    if (mode==2)
        J=imread('02_EKG.bmp');     % source:: http://www.medcitynews.com/index.php/2009/08/most-americans-skeptical-about-health-care-reform-thomson-reuters-survay-says-medcity-morning-read-aug-25-2009/normal-ekg/
        [w,k]=size(J);  Jmin=min(min(J));    Jmax=max(max(J));
    end
    Jw=zeros(w,k);  t=zeros(w,k);   C=zeros(w,k);
    dr=0.5*(r-1);   x0=dr+1;    y0=dr+1;
    lw=ceil(w/r);  rw=mod(w,r);  
    lk=ceil(k/r);  rk=mod(k,r);
    tOtsu=(Jmax-Jmin)*graythresh(J);
    for i=1:lw
        y=y0+(i-1)*r;
        upper = y-dr;
        if (i < lw) || (~rw)    lower = y+dr;
        else
            if (uzupelnianie)   lower = w;
            else                break;
            end
        end    
        for j=1:lk
            x=x0+(j-1)*r;
            left = x-dr;
            if (j < lk) || (~rk)    right = x+dr;
            else
                if (uzupelnianie)   right = k;
                else                break;
                end
            end    
            Jxy=J(upper:lower,left:right);
            M=max(max(Jxy));
            m=min(min(Jxy));
            txy=0.5*M+0.5*m;    Cxy=M-m;
            t(upper:lower,left:right)=txy;     C(upper:lower,left:right)=Cxy;
            if (mode==1)
                if      (Cxy>l)                 Jwxy=zeros(size(Jxy));  Jwxy(Jxy>txy)=1;
                elseif  (txy>tOtsu)             Jwxy=ones(size(Jxy));
                else                            Jwxy=zeros(size(Jxy));
                end
            else
                if      (Cxy>l)                 Jwxy=zeros(size(Jxy));  Jwxy(Jxy<txy)=1;
                elseif  (txy<tOtsu)             Jwxy=ones(size(Jxy));
                else                            Jwxy=zeros(size(Jxy));
                end
            end
            Jw(upper:lower,left:right)=Jwxy;
        end
    end
% Display
    subplot(2,2,1), imshow(J);  xlabel('Input image');
    subplot(2,2,3), imshow(t,[Jmin Jmax]);  xlabel('Threshold matrix t(x,y)');
    subplot(2,2,2), imshow(C,[Jmin Jmax]);  xlabel('Contrast matrix C(x,y)');
    subplot(2,2,4), imshow(Jw);  xlabel('Thresholded image');  set(gcf,'Position',scrsz);
end


%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%  Task #5. Adaptive Thresholding - Bernsen Method                %%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if (task==5)

%%%%%%%%    TO BE MODIFIED     %%%%%%%%
    r=25;           % patch size
    l=60;           % minimum contrast
    mode=2;      % image mode
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    if (mode==2)
        J=imread('02_EKG.bmp');     % source: http://www.medcitynews.com/index.php/2009/08/most-americans-skeptical-about-health-care-reform-thomson-reuters-survay-says-medcity-morning-read-aug-25-2009/normal-ekg/
        [w,k]=size(J);  Jmin=min(min(J));    Jmax=max(max(J));
    end
    Jw=zeros(w,k);  t=zeros(w,k);
    MAX=ordfilt2(J,r*r,ones(r),'symmetric');    MIN=ordfilt2(J,1,ones(r),'symmetric');
    t=0.5*MAX+0.5*MIN;  C=MAX-MIN;
    tOtsu=(Jmax-Jmin)*graythresh(J);
    if (mode==1)
        Jw(J>t)=1;
        Jw(C<l & J<=tOtsu)=0;
    else
        Jw(J<t)=1;
        Jw(C<l & J>=tOtsu)=0;
    end
% Display
    subplot(2,2,1), imshow(J);  xlabel('Input image');
    subplot(2,2,3), imshow(t,[Jmin Jmax]);  xlabel('Threshold matrix t(x,y)');
    subplot(2,2,2), imshow(C,[Jmin Jmax]);  xlabel('Contrast matrix C(x,y)');
    subplot(2,2,4), imshow(Jw);  xlabel('Thresholded image');  set(gcf,'Position',scrsz);
end