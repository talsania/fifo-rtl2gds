setNanoRouteMode -reset
setNanoRouteMode \
    -routeWithTimingDriven true \
    -routeWithSiDriven     true

routeDesign

sroute -connect { corePin } -nets { VDD VSS }

verify_drc
verifyConnectivity -type regular

setAnalysisMode -analysisType onChipVariation -cppr both
timeDesign -postRoute
timeDesign -postRoute -hold

puts "6 route complete."
