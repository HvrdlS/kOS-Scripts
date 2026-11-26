// Settings
set dlng to 95.
lock shipLatlng to ship:geoposition.
set runmode to 1.
until false {
  //Deorbit
  if runmode = 1 {
    print dlng.
    lock steering to retrograde.
    lock steering to retrograde.
    wait until shipLatlng:lng > dlng and shipLatlng:lng < dlng + 2.
    lock steering to retrograde.
    wait 5.
    lock throttle to 1.

    wait until ship:periapsis < 20000.
    lock throttle to 0.
    set runmode to 2.
  }

  //Atmosphere descent and crash
  if runmode = 2 {
   wait until ship:altitude < 70000.
   lock steering to ship:srfretrograde.
   print "We are in atmosphere!".
  }

  when ship:status = "Landed" then {
    print "We crashed!".
    unlock steering.
    unlock throttle.
    print "Alt" + round(ship:altitude, 2)   at (0,1).
  }
}