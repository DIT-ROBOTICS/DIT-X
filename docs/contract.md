# Interface contract

> Generated from `base/eurobot_common/contract.yaml` by `ditx contract md`. Do not edit.

## Systems

The domains of one system run together in one ROS graph (one `ROS_DOMAIN_ID`). A topic between two systems is carried by a domain bridge.

| system | domains |
|---|---|
| `robot` | main, navigation, localization, vision |
| `sima` | sima |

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
| `/robot/localization/local_pose` | `nav_msgs/msg/Odometry` | stream | localization | navigation |  | *(hardware)* Wheel-inertial odometry (the 2026 local_pose, remapped by both bringups); Nav2 reads its velocity from it. |
| `/robot/localization/rival_pose` | `nav_msgs/msg/Odometry` | stream | localization | navigation |  | *(hardware)* Rival robot tracked with the lidar (the 2026 rhino_pose, remapped by both bringups). |
| `/robot/vision/rival_poses` | `geometry_msgs/msg/PoseArray` | sensor | vision | localization, navigation, main | 15 | Detected opponent robots in the map frame. |
| `/robot/vision/cb_robot_pose` | `geometry_msgs/msg/PoseStamped` | stream | vision | localization |  | *(hardware)* Our robot seen by the central beacon camera, map frame (the 2026 cb_camera_pose, remapped by both bringups). header.stamp = capture time of the frame; the EKF fuses it. |
| `/robot/startup/are_you_ready` | `std_msgs/msg/Bool` | command | main | main, navigation, localization, sima |  | 2026 readiness poll from startup_node; navigation (system_check) and localization (monitor) answer it. The SIMAs read it through their domain bridge. |
| `/robot/startup/plan_file` | `std_msgs/msg/String` | command | main | main |  | Behavior tree plan picked at startup (plan code + robot name); bt_engine waits for it. |
| `/robot/startup/game_time` | `std_msgs/msg/Float32` | stream | main | main |  | Seconds since the match started, from startup_node. The SIMAs read it too. |
| `/robot/startup/sima/start` | `std_msgs/msg/Int16` | command | main | sima |  | Start signal for the SIMAs; crosses into their ROS domain through sima's domain bridge. |
| `/robot/startup/ninja/start` | `std_msgs/msg/Int16` | command | main | sima |  | Start signal for the ninja SIMA; crosses through sima's domain bridge. |
| `/robot/startup/sima_game_over` | `std_msgs/msg/Bool` | command | main | vision, sima |  | Tells the SIMAs (and vision) to stop, sima_game_over_trigger_sec after the start. |
| `/robot/startup/initial_pose` | `geometry_msgs/msg/PoseWithCovarianceStamped` | state | main | localization |  | *(lazy)* Start pose of the chosen plan (the 2026 initial_pose, remapped by both bringups). |
| `/robot/startup/plug` | `std_msgs/msg/Bool` | command | firmware | main |  | *(firmware, hardware)* Start cord pulled (true) on the mission board; starts the match. |
| `/robot/firmware/finish/take` | `std_msgs/msg/Int16` | command | firmware | main |  | *(firmware, hardware)* A take finished; data = side index (main marks that side OCCUPIED). |
| `/robot/firmware/finish/put` | `std_msgs/msg/Int16` | command | firmware | main |  | *(firmware, hardware)* A put finished; data = side index (main marks that side EMPTY). |
| `/robot/firmware/finish/flip` | `std_msgs/msg/Int16` | command | firmware | main |  | *(firmware, hardware)* A flip finished; data = side index. |
| `/robot/firmware/pressure` | `std_msgs/msg/Int16MultiArray` | command | firmware | main |  | *(firmware, hardware)* Raw suction pressure sensor readings. |
| `/robot/on_take` | `std_msgs/msg/Int16MultiArray` or `std_msgs/msg/Int16` | command | main | firmware, vision |  | *(firmware, lazy)* Take with one side of the robot. White board - Int16MultiArray; black board - Int16 (side index). Vision starts checking the suction cups on it. |
| `/robot/on_put` | `std_msgs/msg/Int16` | command | main | firmware, vision |  | *(firmware, lazy)* Put down what one side of the robot holds; data = side index. |
| `/robot/on_flip` | `std_msgs/msg/Int16MultiArray` or `std_msgs/msg/Int16` | command | main | firmware |  | *(firmware, lazy)* Flip hazelnuts. Black board - Int16MultiArray; white board - Int16. |
| `/robot/on_cursor_left` | `std_msgs/msg/Bool` | command | main | firmware |  | *(firmware)* Move the left cursor arm (true = out). Name fixed in the mission board firmware. |
| `/robot/on_cursor_right` | `std_msgs/msg/Bool` | command | main | firmware |  | *(firmware)* Move the right cursor arm (true = out). Name fixed in the mission board firmware. |
| `/robot/on_tidy` | `std_msgs/msg/Bool` | command | main | firmware |  | *(firmware)* Tidy (align) the mechanism. Name fixed in the mission board firmware. |
| `/game_score` | `std_msgs/msg/Int32` | command | main |  |  | *(external)* Estimated score at the end of the match, for the dashboard. |
| `/robot/main/dock_side` | `std_msgs/msg/Int16` | command | main | vision, navigation |  | *(lazy)* Side of the robot that docks next (the 2026 /robot/dock_side, remapped by main_bringup and vision_bringup) - 0 front, 1 right, 2 back, 3 left. main owns it; navigation's camera_offset_publisher is a bench tool that fakes main and vision, never part of bringup. |
| `/robot/main/keepout_zone` | `std_msgs/msg/String` | command | main | navigation |  | *(lazy)* Zones the costmap keepout layer closes (the 2026 /keepout_zone, remapped by both bringups). |
| `/robot/main/stop_robot` | `std_msgs/msg/Bool` | state | main | navigation |  | *(lazy)* Stop or resume the controller (the 2026 /stopRobot, remapped by both bringups). |
| `/robot/isDocking` | `std_msgs/msg/Int16` | command | navigation | firmware |  | *(firmware)* 1 while docking_server drives. None of our code listens; the 2026 name is kept because the firmware might (not confirmed). Delete it, or rename it, once that is known. |
| `/robot/vision/dock_pose` | `geometry_msgs/msg/PoseStamped` | command | vision | navigation |  | *(hardware)* Where the robot should dock, from the onboard camera of the docking side, base_footprint frame (the 2026 /detected_dock_pose, remapped by both bringups). |
| `/robot/vision/hazelnut/flip` | `std_msgs/msg/Int32MultiArray` | command | vision | main |  | *(hardware)* Hazelnuts in the scanned row that need a flip (onboard camera). |
| `/robot/docking/pickup` | `std_msgs/msg/Int32MultiArray` | command | vision | main |  | *(hardware)* Hazelnuts that can be picked up at the dock (onboard camera). |
| `/robot/vision/on_take_success` | `std_msgs/msg/Int32MultiArray` | command | vision | main |  | *(hardware)* Which suction cups really hold an object after a take (the 2026 /robot/vision/onTakeSuccess, remapped by main_bringup and vision_bringup). |

*firmware*: name fixed by the micro-ROS firmware; `firmware` = the boards behind the micro-ROS agent. *external*: name fixed by a system outside this workspace that runs on the robot (e.g. a web dashboard). *hardware*: no publisher without the robot hardware, so the sim integration test does not require one. *lazy*: the publisher only exists once the match runs.

## Services

| name | type | server | clients | description |
|---|---|---|---|---|
| `/robot/startup/ready_signal` | `eurobot_interfaces/srv/ReadySignal` | main | * | Startup handshake; each module calls it once it is ready. |

## Actions

| name | type | server | clients | description |
|---|---|---|---|---|
| `/dock_robot` | `opennav_docking_msgs/action/DockRobot` | navigation | main | Drive to a dock pose; how main moves the robot. The name comes from opennav_docking, and ROS 2 Humble cannot remap an action as a whole. |
