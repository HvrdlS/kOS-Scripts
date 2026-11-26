wait 0.
set TargetAp to ship:apoapsis.
set rm to 1.
set done to false.
until done {
  if rm = 1 {
        lock steering to prograde.
        wait until eta:apoapsis < 15.
        print "Preparing for burn".

        wait until eta:apoapsis < 10.
        set rm to 2.
    }

  if rm = 2 {
      lock throttle to 0.01.
      wait 1.
      lock throttle to 1.
      print "Burn Has Started!".
      wait until ship:periapsis > TargetAp - 500.
      lock throttle to 0.01.
      wait 1.
      lock throttle to 0.
      print "Burn has completed!".
    }

  set done to True.
}