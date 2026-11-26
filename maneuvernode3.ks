wait 0.
clearscreen.
lock steering to prograde.
set maneuvertime to time:seconds + eta:apoapsis. // when the burn should start
set myvel to velocityat(ship,maneuvertime):orbit.
set ap to ship:body:altitudeOf(positionAt(ship,maneuvertime))+body:radius. // altitude on burn point
set TargetAp to 2863000 + body:radius. // your target apoapsis.
set smja to (ap + TargetAp) / 2. // your final semimajoraxis
set targetvel to sqrt(body:mu*((2/ap)-(1/smja))). // target speed 
set apvel to myvel:mag. // burn point speed
set needvel to targetvel-apvel. // needed speed
list engines in engList.
set thr to engList[0]:maxthrust. // Engine Thrust
set m to ship:mass.  // Mass 
set e to constant():E. // E constant
set p to engList[0]:isp. // ISP
set g to constant:g0. // Gravitational acceleration constant.
set burn_duration to  abs(g * m * p * (1 - e^(-needvel/(g*p))) / thr). // burn duration
print "Crude Estimated burn duration: " + round(burn_duration) + "s".
print "Needed dv: " + abs(needvel) + " m/s".
lock steering to prograde.
lock t to time:seconds.

until maneuvertime-t-burn_duration/2 <= 60 and maneuvertime-t-burn_duration/2 > 0 {
    clearscreen.
    print "To maneuver left: " + (maneuvertime-t-burn_duration/2) + " Seconds".
    print "Needed dv: " + abs(needvel) + " m/s".
    wait 0.1.
}

lock steering to prograde.
//now we need to wait until the burn vector and ship's facing are aligned
until vang(ship:velocity:orbit, ship:facing:vector) < 0.25 {
    clearscreen.
    print "To maneuver left: " + (maneuvertime-t-burn_duration/2) + " Seconds".
    print "Needed dv: " + abs(needvel) + " m/s".
    wait 0.1.
}

until maneuvertime-t-burn_duration/2 <= 10 {
    clearscreen.
    print "To maneuver left: " + (maneuvertime-t-(burn_duration/2)) + " Seconds".
    print "Needed dv: " + abs(needvel) + " m/s".
    wait 0.1.
}

set ship:control:fore to 0.5.

until maneuvertime-t-burn_duration/2 <= 1 {
    clearscreen.
    print "To maneuver left: " + (maneuvertime-t-(burn_duration/2)) + " Seconds".
    print "Needed dv: " + abs(needvel) + " m/s".
    wait 0.1.
}

set ship:control:fore to 0.

until maneuvertime-t-burn_duration/2 <= 0.5 {
    clearscreen.
    print "To maneuver left: " + (maneuvertime-t-(burn_duration/2)) + " Seconds".
    wait 0.1.
}

set now to time:seconds.
lock t to time:seconds - now.
set myvel1 to ship:velocity:orbit:mag.
set tvel to targetvel.
lock throttle to 1.
until t > burn_duration {
    until t > burn_duration - 1 {
        clearscreen.
        set myvel1 to ship:velocity:orbit:mag.
        print "Time left: " + (burn_duration-t) + " Seconds".
        print "Speed left: " + (tvel-myvel1) + " m/s".
        wait 0.1.
    }

    clearscreen.
    set myvel1 to ship:velocity:orbit:mag.
    print "Time left: " + (burn_duration-t) + " Seconds".
    print "Speed left: " + (tvel-myvel1) + " m/s".
    wait 0.1.
}

lock throttle to max(0, 1-t/0.3).
lock steering to prograde.
set ship:control:fore to -1.
wait 1.
set ship:control:fore to 0.
wait 5.
unlock steering.
unlock throttle.