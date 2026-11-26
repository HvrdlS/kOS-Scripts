function statedetectship {
   if sea = 1   {
       for eng in shipSeaEngines {
            if eng:thrustlimit < 0.1 {
                eng:shutdown.
            }

            if eng:thrustlimit > 0.1 {
                eng:activate.
            }
        }
    }

   if vac = 1 {
       for eng in shipVacEngines {
            if eng:thrustlimit < 0.1 {
                eng:shutdown.
            }

            if eng:thrustlimit > 0.1 {
                eng:activate.
            }
        }
    }
}








function starshipengines {
   if ign = 1 {
        for eng in shipSeaEngines { set eng:thrustlimit to 0. }
        for eng in shipVacEngines { set eng:thrustlimit to 0. }
        statedetectship().
        set command to time:seconds.
        set commandtime to time:seconds - command.
        until commandtime > 5 {
            printing().
            set commandtime to time:seconds - command.
            set sealim to (commandtime-0.6)*90.
            set vaclim to (commandtime-0.25)*90. 
            if commandtime < 0.3 { 
                set vaclim to 1.
                set sealim to 0.
            }

            if commandtime > 0.6 and commandtime < 1 {
                set sealim to 1.
            }
    

            set engS3:thrustlimit to sealim.
            set engS2:thrustlimit to sealim.
            if commandtime > 0.6 and commandtime < 1 {
                set engS1:thrustlimit to sealim.
            } else if commandtime > 0.6 {
                set engS1:thrustlimit to sealim-60.
            }

            if commandtime < 0.3 {
                set engS4:thrustlimit to vaclim.
                set engS6:thrustlimit to vaclim.
            } else {
                set engS4:thrustlimit to vaclim-60.
                set engS6:thrustlimit to vaclim-60.
            }

            set engS5:thrustlimit to vaclim.
            statedetectship().
        }

        for eng in shipSeaEngines { set eng:thrustlimit to 100. }
        for eng in shipVacEngines { set eng:thrustlimit to 100. }
        
   } else if ign = 0 {
        if engineabortmode = 0 { 
            for eng in shipSeaEngines { eng:shutdown. }
            for eng in shipVacEngines { eng:shutdown. }
        } else if engineabortmode = 1 {
            set command to time:seconds.
            set commandtime to time:seconds - command.
            until commandtime > 1 {
                clearscreen.
                print "Entered starshipengines".
                print "ign = " + ign.
                print "engineabortmode = " + engineabortmode.
                print "vac = " + vac.
                print "sea = " + sea.
                print commandtime.
                set commandtime to time:seconds - command.
                if vac = 1 {
                    set vaclim to 100-commandtime*320.
                    if commandtime > 0.3 and commandtime < 0.9 {
                        set vaclim to 1.
                    }

                    for eng in shipVacEngines { set eng:thrustlimit to vaclim. }
                }

                if sea = 1 {
                    set sealim to 100-commandtime*320.
                    if commandtime > 0.37 and commandtime < 0.9 {
                        set sealim to 1.
                        for eng in shipSeaEngines { set eng:thrustlimit to sealim. }
                    } else {
                        if commandtime < 0.9 {
                            set engS1:thrustlimit to max(1,sealim).
                            set engS2:thrustlimit to max(1,sealim+50).
                            set engS3:thrustlimit to max(1,sealim+100).
                        } else {
                            for eng in shipSeaEngines { set eng:thrustlimit to sealim. }
                        }
                        
                    }
                }

                statedetectship().
            }

            if vac = 1 { for eng in shipVacEngines { eng:shutdown. } }
            if sea = 1 { for eng in shipVacEngines { eng:shutdown. } }
        }
   }
}

lock throttle to 1.
set shipSeaEngines to list().
set i to 0.
until i >= 3 {
    set i to i + 1.
    shipSeaEngines:add(ship:partstagged("VectorS" + i)[0]).
}

set shipVacEngines to list().
set i to 0.
until i >= 3 {
    set i to i + 1.
    shipVacEngines:add(ship:partstagged("VectorVac" + i)[0]).
}


wait 2.
set ign to 0.
set vac to 1.
set sea to 0.
starshipengines().
print "Periapsis starts to rise, vacuum engines shutdown, T+: ".
set vac to 0.
for eng in shipVacEngines { set eng:thrustlimit to 100. }
lock throttle to 1.
wait 5.
set sea to 1.
starshipengines().
set sea to 0.
for eng in shipSeaEngines { set eng:thrustlimit to 100. }
print "SECO-1, dumping fuel, starting experiments, T+: ".