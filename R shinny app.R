
# -- clearing environment
rm(list = ls()) 


#loading all libraries 
library(shiny)
library(readxl)
library(dplyr)


#   ---------------- Q1 Q2 AND Q3 Combined---------------------------------------------



df1 <- read_excel("CA3-G2.xlsx", sheet = 1) #we are loading dataset from excel sheet=1

# We are Formatting  columns below
df1 <- df1 %>%
  mutate(
    IDNum = as.numeric(IDNum),
    Surname = as.character(Surname),
    Forename = as.character(Forename),
    DoB = as.Date(DoB, format = "%Y-%m-%d"),
    NewAge = as.numeric(NewAge),
    Salary = as.numeric(Salary),
    NewID = as.numeric(NewID),
    AgeRange = as.factor(AgeRange),
    Education = as.factor(Education),
    Criminal_Record = as.factor(Criminal_Record),
    Weight = as.numeric(Weight),
    Height = as.numeric(Height),
    Health = as.factor(Health),
    AdditionalID = as.character(AdditionalID))

# --------------------------- Seperating  numeric and categorical variables ---------------------------
numericVar <- names(df1)[sapply(df1, is.numeric)]
catVariables <- names(df1)[sapply(df1, is.factor)]

# --------------------------- Given below is our UI logic ----------------------------------
ui <- fluidPage(
  titlePanel("Population Data Visualisation"),
  
  tabsetPanel(
# --------------------------- Tab 1: Plots for Two variables ---------------------------------------------------

  tabPanel("Two-Variable Plot",  
             sidebarLayout(
               sidebarPanel(
                 selectInput("xVar", "Select X variable: ", choices = names(df1), selected = "Education"),
                 selectInput("yVar", "Select Y variable:  ", choices = names(df1), selected = "Weight"),
                 checkboxInput("colorByCat", "Color by categorical variable", FALSE), 
                 uiOutput("colorVarUI")
               ),
               mainPanel(
                 textOutput("plotType"), plotOutput("mainPlot")
               )
             )
    ),
    
# --------------------------- Tab 2: Plots for Single variable -----------------------------------------

    tabPanel("Single-Variable Plot",  
             sidebarLayout(
               sidebarPanel(
                 selectInput("singleVar", "Select Variable:", choices = names(df1)),
                 uiOutput("binSliderUI")
               ),
               mainPanel(
                 plotOutput("singlePlot"), tableOutput("summaryTable")
               )
             )
    )
  )
)

# --------------------------- Given below is our server logic--------------------------------------------------------


server <- function(input, output, session) {
  
  # --------------------------- Tab 1: Two-Variable Plot ---------------------------------------------------
  
  # We are showing categorical variable selector if coloring is enabled
  
  output$colorVarUI <- renderUI({
    if(input$colorByCat){
      selectInput("catVar", "Please Select Categorical variable for colour: ", choices = catVariables)
    }
  })
  
  # Determining  plot type for  plotting two variable plot
  
  output$plotType <- renderText({
    xData <- df1[[input$xVar]]
    yData <- df1[[input$yVar]]
    
    if (!(input$xVar %in% numericVar || input$xVar %in% catVariables) ||
        !(input$yVar %in% numericVar || input$yVar %in% catVariables)) {
      return("Cannot plot! selected  variable is not numeric or factor.")
    }
    
    if (input$xVar == input$yVar) return("Warning! X and Y are the same.")
    
    if (is.numeric(xData) && is.numeric(yData)) return("Scatterplot  (numeric vs numeric) ")
    if ((is.numeric(xData) && is.factor(yData)) || (is.factor(xData) && is.numeric(yData))) return("Boxplot  (numeric vs categorical)")
    return("Barplot (categorical vs categorical)")
  })
  
  # we are setting legend position based on the conditon selected 
  
  output$mainPlot <- renderPlot({
    xData <- df1[[input$xVar]]
    yData <- df1[[input$yVar]]
    
    # Checking if its choice is valid
    if (!(input$xVar %in% numericVar || input$xVar %in% catVariables) ||
        !(input$yVar %in% numericVar || input$yVar %in% catVariables) ||
        input$xVar == input$yVar) {
      plot.new()
      text(0.5, 0.5, "No plot to show", col = "red", cex=1.5)
      return()
    }
    
    # Coloring logic
    if(input$colorByCat && !is.null(input$catVar)){
      colVar <- as.factor(df1[[input$catVar]])
      colors <- rainbow(nlevels(colVar))[as.numeric(colVar)]
      
      # Setting legend position and size based on input selected.
      legendPos <- if(input$catVar == "Education") "bottom" else "topright"
      legendCex <- if(input$catVar == "AgeRange") 0.7 else 1
      legendNcol <- if(input$catVar == "Education") 2 else 1
    } else {
      colors <- "blue"
      legendPos <- NULL
      legendCex <- 1
      legendNcol <- 1
    }
    
    # Our Scatterplot logic
    
    if(is.numeric(xData) && is.numeric(yData)){
      plot(xData, yData, xlab=input$xVar, ylab=input$yVar, pch=19, col=colors, main="Scatterplot")
      if(input$colorByCat && !is.null(input$catVar)){
        legend(legendPos, legend=levels(colVar), col=rainbow(nlevels(colVar)), pch=19, cex=legendCex, ncol=legendNcol)
      }
    } 
    # Our Boxplot logic
    
    else if ((is.numeric(xData) && is.factor(yData)) || (is.factor(xData) && is.numeric(yData))){
      if(is.factor(xData)) {
        boxplot(yData ~ xData, xlab=input$xVar, ylab=input$yVar, col=colors, main="Boxplot (numerical vs categorical)")
      } else {
        boxplot(xData ~ yData, xlab=input$xVar, ylab=input$yVar, col=colors, main="Boxplot (numerical vs categorical)")
      }
      
      if(input$colorByCat && !is.null(input$catVar)){
        legend(legendPos, inset=if(input$catVar=="Education") c(0, -0.15) else c(0,0),
               legend=levels(colVar), fill=rainbow(nlevels(colVar)), horiz=(input$catVar=="Education"),
               xpd=TRUE, cex=legendCex, ncol=legendNcol)
      }
    } 
    
    # Our Barplot logic
    
    else {
      tbl <- table(xData, yData)
      barplot(tbl, beside=TRUE, col=colors,
              legend.text = if(input$colorByCat) levels(colVar) else NULL,
              args.legend = if(input$colorByCat){
                list(x=legendPos,
                     inset=if(input$catVar=="Education") c(0, -0.2) else c(0,0),
                     horiz=(input$catVar=="Education"),
                     xpd=TRUE,
                     cex=legendCex,
                     ncol=legendNcol)
              } else NULL,
              main="Barplot (cat vs cat)", xlab=input$xVar, ylab="Count")
    }
  })
  
  # --------------------------- Tab 2: Single-Variable Plot ----------------------------------
  
  # slider for numeric bins
  output$binSliderUI <- renderUI({
    var <- df1[[input$singleVar]]
    if(input$singleVar %in% numericVar){
      sliderInput("bins", "Number of bins: ", min=5, max=50, value=15)
    }
  })
  
  # Here we are rendering our single variable plot
  output$singlePlot <- renderPlot({
    var <- df1[[input$singleVar]]
    
    if(input$singleVar %in% numericVar){
      bins <- if(!is.null(input$bins)) input$bins else 15
      hist(var, breaks=bins, col="lightblue", main=paste("Histogram of", input$singleVar), xlab=input$singleVar)
    } 
    else if(input$singleVar %in% catVariables){
      tbl <- table(var)
      barplot(tbl, col="lightgreen", main=paste("Barplot of", input$singleVar), ylab="Count")
    } 
    else {
      plot.new()
      text(0.5, 0.5, "Cannot plot this variable", col="red", cex=1.5)
    }
  })
  
  # Here we are rendering our summary table for single variable plot

  output$summaryTable <- renderTable({
    var <- df1[[input$singleVar]]
    
    if(input$singleVar %in% numericVar){
      as.data.frame(t(summary(var)))
    } else if(input$singleVar %in% catVariables){
      data.frame(table(var))
    } else {
      data.frame(Message="Selected variable is not numeric or factor")
    }
  })
  
}


#---------Running our shinny application----------------------------
shinyApp(ui, server)

