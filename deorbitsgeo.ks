// Settings
set runmode to 1.
set done to False.
until done {
  //Deorbit
  if runmode = 1 {
     wait until eta:apoapsis < 60.
     lock steering to retrograde.
     wait 5.
     lock throttle to 1.

    wait until ship:periapsis < -40000.
    lock throttle to 0.
    set runmode to 2.
  }

  //Atmosphere descent and crash
  if runmode = 2 {
     wait until ship:altitude < 70000.
     print "We are in atmosphere!".
     set runmode to 3.
    }

  if runmode = 3 {
    when ship:status = "Landed" then {
     print "We crashed!".
     unlock steering.
     unlock throttle.
     set done to True.
    }
  }
}