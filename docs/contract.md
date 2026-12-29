# Interface contract

> Generated from `base/eurobot_common/contract.yaml` by `ditx contract md`. Do not edit.

## QoS profiles

| profile | reliability | durability | history | depth |
|---|---|---|---|---|
| `sensor` | best_effort | volatile | keep_last | 1 |
| `state` | reliable | transient_local | keep_last | 1 |
| `command` | reliable | volatile | keep_last | 10 |
| `stream` | reliable | volatile | keep_last | 10 |

## Topics

| name | type | QoS | publisher | subscribers | rate | description |
|---|---|---|---|---|---|---|
| `/robot/startup/status` | `eurobot_interfaces/msg/StartupStatus` | state | main | * |  | Which domains have reported ready; all_ready gates the match start. |
| `/robot/system/heartbeat` | `eurobot_interfaces/msg/ModuleHeartbeat` | sensor | * | main | 1 | One message per module per second; missing heartbeats mean a dead module. |
| `/robot/localization/pose` | `nav_msgs/msg/Odometry` | stream | localization | navigation, main | 50 | Fused robot pose in the map frame (the 2026 final_pose; child_frame_id = robot frame, pose.covariance from the EKF). header.stamp = time of the newest fused measurement. |
| `/robot/vision/rival_poses` | `geometry_msgs/msg/PoseArray` | sensor | vision | localization, navigation, main | 15 | Detected opponent robots in the map frame. |
| `/robot/startup/are_you_ready` | `std_msgs/msg/Bool` | command | main | main, navigation, localization |  | 2026 readiness poll from startup_node; navigation (system_check) and localization (monitor) answer it. The SIMAs read it through their domain bridge. |
| `/robot/startup/plan_file` | `std_msgs/msg/String` | command | main | main |  | Behavior tree plan picked at startup (plan code + robot name); bt_engine waits for it. |
| `/robot/startup/game_time` | `std_msgs/msg/Float32` | stream | main | main |  | Seconds since the match started, from startup_node. The SIMAs read it too. |
| `/robot/startup/sima/start` | `std_msgs/msg/Int16` | command | main |  |  | Start signal for the SIMAs (outside DIT-X, through their domain bridge). |
| `/robot/startup/ninja/start` | `std_msgs/msg/Int16` | command | main |  |  | Start signal for the ninja SIMA (outside DIT-X). |
| `/robot/startup/sima_game_over` | `std_msgs/msg/Bool` | command | main | vision |  | Tells the SIMAs (and vision) to stop, sima_game_over_trigger_sec after the start. |
| `/robot/startup/plug` | `std_msgs/msg/Bool` | command | firmware | main |  | *(firmware, hardware)* Start cord pulled (true) on the mission board; starts the match. |
| `/robot/firmware/finish/take` | `std_msgs/msg/Int16` | command | firmware | main |  | *(firmware, hardware)* A take finished; data = side index (main marks that side OCCUPIED). |
| `/robot/firmware/finish/put` | `std_msgs/msg/Int16` | command | firmware | main |  | *(firmware, hardware)* A put finished; data = side index (main marks that side EMPTY). |
| `/robot/firmware/finish/flip` | `std_msgs/msg/Int16` | command | firmware | main |  | *(firmware, hardware)* A flip finished; data = side index. |
| `/robot/firmware/pressure` | `std_msgs/msg/Int16MultiArray` | command | firmware | main |  | *(firmware, hardware)* Raw suction pressure sensor readings. |
| `/robot/on_cursor_left` | `std_msgs/msg/Bool` | command | main | firmware |  | *(firmware)* Move the left cursor arm (true = out). Name fixed in the mission board firmware. |
| `/robot/on_cursor_right` | `std_msgs/msg/Bool` | command | main | firmware |  | *(firmware)* Move the right cursor arm (true = out). Name fixed in the mission board firmware. |
| `/robot/on_tidy` | `std_msgs/msg/Bool` | command | main | firmware |  | *(firmware)* Tidy (align) the mechanism. Name fixed in the mission board firmware. |
| `/robot/main/dock_side` | `std_msgs/msg/Int16` | command | main | vision |  | Side of the robot that docks next (the 2026 /robot/dock_side, remapped by main_bringup). The 2026 navigation camera_offset_publisher publishes the old name too: pick one owner before navigation moves to DIT-X. |
| `/robot/vision/hazelnut/flip` | `std_msgs/msg/Int32MultiArray` | command | vision | main |  | *(hardware)* Hazelnuts in the scanned row that need a flip (onboard camera). |
| `/robot/docking/pickup` | `std_msgs/msg/Int32MultiArray` | command | vision | main |  | *(hardware)* Hazelnuts that can be picked up at the dock (onboard camera). |
| `/robot/vision/on_take_success` | `std_msgs/msg/Int32MultiArray` | command | vision | main |  | *(hardware)* Which suction cups really hold an object after a take (the 2026 /robot/vision/onTakeSuccess, remapped by main_bringup). |

*firmware*: name fixed by the micro-ROS firmware; `firmware` = the boards behind the micro-ROS agent. *external*: name fixed by a system outside this workspace that runs on the robot (e.g. a web dashboard). *hardware*: no publisher without the robot hardware, so the sim integration test does not require one.

## Services

| name | type | server | clients | description |
|---|---|---|---|---|
| `/robot/startup/ready_signal` | `eurobot_interfaces/srv/ReadySignal` | main | * | Startup handshake; each module calls it once it is ready. |

## Actions

| name | type | server | clients | description |
|---|---|---|---|---|
