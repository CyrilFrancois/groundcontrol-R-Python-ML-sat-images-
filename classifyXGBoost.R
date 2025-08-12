#https://zia207.github.io/geospatial-data-science.github.io/exboost.html
#https://www.gis-blog.com/xgboost-for-landcover-classification-in-r/
#https://www.rdocumentation.org/packages/raster/versions/2.9-5/topics/writeRaster

#>>>  Rscript classifyXGBoost.R 'input/test/peuimporte.shp' 'input/test/rgbx.tif' 'output/test.tif'

# When a package is needed, launch the R console and type the required library in " "
# install.packages("rgdal")

cat("\tBegining classifyXGBoost.R\n")

library(raster)
library(xgboost)

###0. Read the arguments
args = commandArgs(trailingOnly=TRUE)

if (length(args)!=3) {
	stop("ERROR calling classifyXGBoost.R ; need three arguments.\n>>> Rscript classifyXGBoost 'path/label.shp' 'path/rgbx.tif' 'path/save.tif'", call.=FALSE)
}

###1. Load data into R
cat("\t1. Load data into R\n")

lab <- shapefile(args[1])
ras <- stack(args[2])

ras
lab <- lab[,ncol(lab)] #Get last column with the class
lab

###2. Prepare Training Data
cat("\t2. Prepare Training Data (long if huge data)\n")
cat("\t2.1) Extract\n")
vals <- extract(ras,lab)

cat("\t2.2) Matrixize the extract\n")
train <- data.matrix(vals)

cat("\t2.3) Divide classes into n class from 0 to n\n")
#-1 to every class to start at zero
classes <- as.numeric(as.factor(lab@data$class)) - 1


###3. Train the xgBoost model
cat("\t3. Train the xgBoost model\n")

xgb <- xgboost(data = train, 
               label = classes, 
               eta = 0.1,							# control the learning rate
               max_depth = 6, 						# depth of a tree 
               nround=100, 							# the max number of iterations
               objective = "multi:softmax",
               num_class = length(unique(classes)),
               nthread = 3)
               
###4. Use the model to classify a raster
cat("\t4. Use the model to classify a raster\n")

#Note memory problem ?
result   <- predict(xgb, ras[1:(nrow(ras)*ncol(ras))])
res      <- raster(ras)
res      <- setValues(res,result+1)

###5. Save the result
cat("\t5. Save the result\n")
cat("\t\tas ", args[3], "\n")
rf <- writeRaster(res, filename=args[3], format="GTiff", overwrite=TRUE)

cat("\tEnd\n")

