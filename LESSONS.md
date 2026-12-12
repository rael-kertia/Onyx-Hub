# Lessons Learned

- RoEmpire V4 diagnosis printed the shared callback table but never assigned it to `sharedState`, so targeted `_nodes` fields were silently skipped; explicitly capture `Buy.Activated` upvalue 1 before dumping per-node state.

- Rojek diagnostic v2 placed verbose object inventories before module-source extraction, exhausting the 95 KB report limit; prioritize targeted ModuleScript source and keep inventories compact.
- Rojek vehicle diagnosis must resolve the live vehicle from `Humanoid.SeatPart` and its Model ancestor; a guessed `RojekRuntime.Vehicles.Motor_<UserId>` path can miss the actual seated motor.
- Rojek diagnostic output kept stale v5.0 labels and scanned bootstrap after verbose collectors; centralize the visible version at v5.2 and run bootstrap first to preserve initialization evidence.
- Rojek auto-navigation controls were registered on Onyx FeatureScroll but hidden on the Home page; resolve the actual PlayerGui root and activate Nav_Automation after ChildAdded registration.
- Rojek Onyx lookup failed when the executor parented the hub outside PlayerGui; search PlayerGui, CoreGui, and gethui, and copy the exact failure stage to clipboard.
- Rojek Auto Nav must not depend on the main Onyx FeatureScroll; give it a standalone Onyx-styled ScreenGui, and measure speed from chassis displacement because the game's vehicle chassis may be Anchored so AssemblyLinearVelocity can stay zero.
- A disabled Rojek Auto Nav must not write throttle or brake every frame; only neutralize its own input once when switching off, otherwise manual driving is overridden.
- Rojek Auto Nav speed control must not clamp its target to the vehicle's original `EffectiveSpeed`; apply a temporary client-side speed/acceleration override while enabled and restore the original attributes when disabled.
- Rojek Auto Nav obstacle handling must not brake indefinitely on a forward ray hit; probe both sides with Spherecast, steer toward the clearer lane, and use timed reverse recovery when blocked or stalled.
- Rojek Auto Nav must not disable the initialized native AutoDriveController for traffic handling; delegate vehicle routing, car/pedestrian detection, and idle RoadGraph wandering to it, and use the game's SpawnMotor action plus the owned DriverSeat for auto-mounting.
- Rojek Auto Nav must remain idle when there is neither an active order nor an active map route; use native AutoDrive only for accepted order phases, and follow NavigationController.ActiveWaypoints separately for user-selected navigation so the native no-order wander branch never starts.
- Rojek map/facility navigation state belongs to HudController.GetMapNavigation/GetServiceNavigation, not NavigationController.ActiveWaypoints; use the returned target plus waypoints so stale compact-order routes cannot trigger driving.

- Rojek map Auto Nav terlalu lambat karena throttle dibatasi 0.35 saat menghindari hambatan dan 0.45 saat belokan tajam; tingkatkan respons gas dan lookahead tanpa menonaktifkan deteksi tabrakan.

- Rojek custom map navigator reacted to every forward Spherecast hit across 18 studs, making distant NPC traffic trigger premature avoidance/braking; restrict avoidance to a near-field hit and reserve reverse for immediate blockage.

- Rojek native AutoDrive kept withholding throttle because its override required room > speed²/28+22 and stop=false; relax the threshold to 10 studs and allow throttle override for distant detections while preserving near-field braking.
- Rojek order Auto Nav must not delegate normal order legs to the stock AutoDrive speed planner: it caps desired speed at 34 and slows corners; follow the accepted order's NavigationController waypoints with the same boosted Onyx steering, retaining native AutoDrive only when those waypoints are unavailable.
- Rojek Auto Nav speed limit is displayed in km/h while the vehicle controller consumes studs/second; convert the limit by dividing by 3.6 and enforce it against displacement-derived speed, otherwise a 75 km/h setting can reach roughly 127 km/h. Preserve native EffectiveHandling and smooth/limit steering instead of forcing an oversized handling value.
- Rojek Luau helper functions that reference local state or helpers must be declared after those locals; defining speedLimitedInputs/smoothSteer before measuredSpeed, setInputs, and steering state made them resolve as globals and caused runtime errors.
- Rojek Auto Nav became capped near 10 km/h because EffectiveSpeed was divided by 3.6 and EffectiveAcceleration was forcibly replaced; keep EffectiveSpeed in the game's native scale and preserve native acceleration, while enforcing the km/h UI limit separately from measured chassis speed.
- Rojek Auto Nav stayed near 10 km/h because low acceleration (native 9.36) combined with throttle taper and an 18-stud waypoint slowdown; boost EffectiveAcceleration to 45, keep at least 0.65 throttle below target, and apply arrival slowdown only within 7 studs.
- Rojek Auto Nav must disable native AutoDrive and hold brake during AtPickup/PickupProcessing/AtDropoff, smooth steering only once per frame, stop within the route end radius, use the vehicle CurrentSpeed attribute (unit assumption still needs in-game verification), and publish a cleanup hook before rebuns/re-execution.
- Rojek Auto Nav anti-stuck recovery must re-arm after the forward escape phase if speed never reaches 2 studs/s; otherwise the recovery state can remain latched and never start the next reverse attempt.
- Rojek Auto Nav findProgress syntax broke when the local searchRange helper was added without its closing `end`; replace the whole helper block and verify nested function/loop closures before committing.
