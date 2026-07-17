set waves $env(WAVES)
if { $waves == 1 } {
    do ./waves/waves.tcl
} else {
    puts "Waves are not included"
}
run -all
