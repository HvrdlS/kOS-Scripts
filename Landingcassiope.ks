//Settings
set entryburnalt to 40000.
lock alt to ship:altitude - 20.
lock azimuth to 170.
set targetspeedonentry to 500.
lock myvel to ship:velocity:surface:mag.
lock ap to ship:apoapsis.
set rm to 1.
until false {
    //Ascent to Apoapsis and orient for entry burn
    if rm = 1 { 
        lock steering to heading(azimuth, 90).
        rcs on.
        sas off.
        lock throttle to 0.
        toggle ag7.

        wait until alt < ap - 5000 and ship:verticalspeed < -10.
        lock retro to -1 * ship:velocity:surface.
        lock entrysteer to -1 * 90 - vang(retro, ship:up:vector) - 20.
        lock steering to heading(Azimuth, entrysteer).
        set rm to 2.
    }

    //Entry burn performing
    if rm = 2 {
        wait until alt < entryburnalt + 50.
        lock throttle to 1.
        wait 1.
        toggle ag6.

        wait until myvel < targetspeedonentry.
        lock throttle to 0.
        lock ascentsteer to -1 * 90 - vang(retro, ship:up:vector) + 20.
        lock steering to heading(Azimuth, ascentsteer).
        set rm to 3.
    }

    //Hoverslam
    if rm = 3 {
        lock g to constant:g * body:mass / body:radius^2.
        lock maxDecel to (ship:availablethrust / ship:mass) - g.	
        lock stopDist to ship:verticalspeed^2 / (2 * maxDecel).		
        lock idealThrottle to stopDist / alt.		
        lock impactTime to altit / abs(ship:verticalspeed).
        wait until alt < stopDist + 500.
        lock steering to srfretrograde.

        wait until alt < stopDist.
        lock throttle to idealThrottle.
        wait 15.
        lock steer to vang(ship:facing:vector, up:vector).
        lock steering to heading(Azimuth + 90, steer).
        wait 1.5.
        lock steering to heading(Azimuth + 180,steer).
        wait 1.5.
        unlock steering.
        lock throttle to 0.
    }

    break.
}	