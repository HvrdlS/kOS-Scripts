wait 2.
print "Logging Telemetry for Upper Stage - Powered by kOS & HardiX".

CD("0:/telemetrydata/telemetry/").

if exists("0:/telemetrydata/telemetry/upperstage_speed.txt") { // Basically reset log files so they don't get massive over time
    deletePath("0:/telemetrydata/telemetry/upperstage_speed.txt").
    log "NO DATA" to upperstage_speed.txt.
}
if exists("0:/telemetrydata/telemetry/upperstage_altitude.txt") {
    deletePath("0:/telemetrydata/telemetry/upperstage_altitude.txt").
    log "NO DATA" to upperstage_altitude.txt.
}
if exists("0:/telemetrydata/telemetry/upperstage_apoapsis.txt") {
    deletePath("0:/telemetrydata/telemetry/upperstage_apoapsis.txt").
    log "NO DATA" to upperstage_apoapsis.txt.
}
if exists("0:/telemetrydata/telemetry/upperstage_etatoapoapsis.txt") {
    deletePath("0:/kaiospace/telemetry/upperstage_etatoapoapsis.txt").
    log "NO DATA" to upperstage_etatoapoapsis.txt.
}
if exists("0:/telemetrydata/telemetry/upperstage_periapsis.txt") {
    deletePath("0:/telemetrydata/telemetry/upperstage_periapsis.txt").
    log "NO DATA" to upperstage_periapsis.txt.
}
if exists("0:/telemetrydata/telemetry/upperstage_inclination.txt") {
    deletePath("0:/telemetrydata/telemetry/upperstage_inclination.txt").
    log "NO DATA" to upperstage_inclination.txt.
}

until false { // Infinite loop
    log floor(ship:airspeed * 3.6) to upperstage_speed.txt. // Log in rounded KM/h
    log floor(ship:altitude / 1000, 1) to upperstage_altitude.txt. // Log in rounded KM
    log floor(ship:apoapsis / 1000, 1) to upperstage_apoapsis.txt. 
    log floor(eta:apoapsis, 2) to upperstage_etatoapoapsis.txt. 
    log floor(ship:periapsis / 1000, 1) to upperstage_periapsis.txt. 
    log floor(ship:orbit:inclination, 1) to upperstage_inclination.txt. 
    wait 0.1. // Slow down the script if it's lagging you
}
