optDesign -postRoute
optDesign -postRoute -hold

addFiller -cell { feedth9 feedth3 feedth } -prefix FILLER

ecoRoute

verify_drc
verifyConnectivity -type regular

timeDesign -postRoute
timeDesign -postRoute -hold

streamOut fifo_final.gds \
    -libName fifo_lib    \
    -units   1000

puts "Stage 7 (signoff + GDS) complete."
