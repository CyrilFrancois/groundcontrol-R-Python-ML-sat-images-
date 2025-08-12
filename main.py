
#The .SHP file containing point features with n classes numerical,
#not necessarily the same number of points in each class or numbered from 1 to n 
#(class hole, n+8, 0 accepted ; no character) 
lab = 'input/test/peuimporte.shp'
#The .TIF file containing the x rgb layer and more.
rgb = 'input/test/rgbx.tif'
#The .TIF file where to save the classification
#(Can't create folder)
sav = 'output/test.tif'

    
if __name__ == '__main__':
    import time
    print(time.strftime("<Begining %Y-%m-%d %H:%M:%S>", time.gmtime()))
    start_time = time.clock()
    
    try:
        import subprocess
        subprocess.check_call(['Rscript', 'classifyXGBoost.R', lab, rgb, sav])
    except Exception as e: 
        print(e)
        print("End ERROR")
    
    print(time.strftime("<   End   %Y-%m-%d %H:%M:%S>", time.gmtime()))
    print time.clock() - start_time, "seconds"
