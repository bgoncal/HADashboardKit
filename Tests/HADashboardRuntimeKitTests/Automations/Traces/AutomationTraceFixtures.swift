import Foundation
@testable import HADashboardRuntimeKit

/// Traces as a server answered them (Home Assistant 2026.12.3), with the variables that hold whole
/// states left out and the long descriptions cut.
enum AutomationTraceFixtures {
    static func value(_ json: String) -> HADashboardValue {
        (try? HADashboardValue(json: Data(json.utf8))) ?? .null
    }

    /// `trace/list` of an automation whose condition never held: five runs, oldest first.
    static let list = value(#"""
    [
     {
      "last_step": "condition/0/entity_id/0",
      "run_id": "929f5644e8e6d1e3196d0055636f472e",
      "state": "stopped",
      "script_execution": "failed_conditions",
      "timestamp": {
       "start": "2026-12-21T23:30:00.130228+00:00",
       "finish": "2026-12-21T23:30:00.130435+00:00"
      },
      "domain": "automation",
      "item_id": "1700000000001",
      "trigger": "state of binary_sensor.front_door"
     },
     {
      "last_step": "condition/0/entity_id/0",
      "run_id": "d3529a998d74c3d8d8ab3b0e4d07296b",
      "state": "stopped",
      "script_execution": "failed_conditions",
      "timestamp": {
       "start": "2026-12-21T23:40:00.129810+00:00",
       "finish": "2026-12-21T23:40:00.130431+00:00"
      },
      "domain": "automation",
      "item_id": "1700000000001",
      "trigger": "state of binary_sensor.front_door"
     },
     {
      "last_step": "condition/0/entity_id/0",
      "run_id": "187504b839081e98a657f4993b69448b",
      "state": "stopped",
      "script_execution": "failed_conditions",
      "timestamp": {
       "start": "2026-12-22T00:00:00.448743+00:00",
       "finish": "2026-12-22T00:00:00.448873+00:00"
      },
      "domain": "automation",
      "item_id": "1700000000001",
      "trigger": "state of binary_sensor.front_door"
     },
     {
      "last_step": "condition/0/entity_id/0",
      "run_id": "ba9adce8799a6967348c5a14ec3b5290",
      "state": "stopped",
      "script_execution": "failed_conditions",
      "timestamp": {
       "start": "2026-12-22T00:10:00.450331+00:00",
       "finish": "2026-12-22T00:10:00.450663+00:00"
      },
      "domain": "automation",
      "item_id": "1700000000001",
      "trigger": "state of binary_sensor.front_door"
     },
     {
      "last_step": "condition/0/entity_id/0",
      "run_id": "6d369d2987cb74c0e77375297c3d600e",
      "state": "stopped",
      "script_execution": "failed_conditions",
      "timestamp": {
       "start": "2026-12-22T00:20:00.451171+00:00",
       "finish": "2026-12-22T00:20:00.451451+00:00"
      },
      "domain": "automation",
      "item_id": "1700000000001",
      "trigger": "state of binary_sensor.front_door"
     }
    ]
    """#)

    /// `trace/get` of a run stopped by its condition.
    static let failedConditions = value(#"""
    {
     "last_step": "condition/0/entity_id/0",
     "run_id": "6d369d2987cb74c0e77375297c3d600e",
     "state": "stopped",
     "script_execution": "failed_conditions",
     "timestamp": {
      "start": "2026-12-22T00:20:00.451171+00:00",
      "finish": "2026-12-22T00:20:00.451451+00:00"
     },
     "domain": "automation",
     "item_id": "1700000000001",
     "trigger": "state of binary_sensor.front_door",
     "trace": {
      "trigger/0": [
       {
        "path": "trigger/0",
        "timestamp": "2026-12-22T00:20:00.451242+00:00",
        "changed_variables": {
         "trigger": {
          "id": "0",
          "idx": "0",
          "alias": null,
          "platform": "state",
          "entity_id": "binary_sensor.front_door",
          "for": null,
          "attribute": null,
          "description": "state of binary_sensor.front_door"
         }
        }
       }
      ],
      "condition/0": [
       {
        "path": "condition/0",
        "timestamp": "2026-12-22T00:20:00.451319+00:00",
        "result": {
         "result": false
        }
       }
      ],
      "condition/0/entity_id/0": [
       {
        "path": "condition/0/entity_id/0",
        "timestamp": "2026-12-22T00:20:00.451395+00:00",
        "result": {
         "result": false,
         "state": "off",
         "wanted_state": "on"
        }
       }
      ]
     },
     "config": {
      "id": "nh_front_door_notify",
      "alias": "Front door opened",
      "triggers": [
       {
        "trigger": "state",
        "entity_id": "binary_sensor.front_door",
        "to": "on"
       }
      ],
      "conditions": [
       {
        "condition": "state",
        "entity_id": "input_boolean.vacation_mode",
        "state": "on"
       }
      ],
      "actions": [
       {
        "action": "persistent_notification.create",
        "data": {
         "title": "Front door",
         "message": "The front door opened while in vacation mode."
        }
       }
      ]
     },
     "blueprint_inputs": null,
     "context": {
      "id": "01MADHX3A3S9QBVJ2XNHYGV6N1",
      "parent_id": "01MADHX3A29CZFKA6A1Q8HNHDV",
      "user_id": null
     }
    }
    """#)

    /// `trace/get` of a run that performed its one action.
    static let finished = value(#"""
    {
     "last_step": "action/0",
     "run_id": "24436a231004663058c052c58d0aac08",
     "state": "stopped",
     "script_execution": "finished",
     "timestamp": {
      "start": "2026-12-22T00:15:00.134970+00:00",
      "finish": "2026-12-22T00:15:00.136197+00:00"
     },
     "domain": "automation",
     "item_id": "1700000000001",
     "trigger": "time pattern",
     "trace": {
      "trigger/0": [
       {
        "path": "trigger/0",
        "timestamp": "2026-12-22T00:15:00.135043+00:00",
        "changed_variables": {
         "trigger": {
          "id": "0",
          "idx": "0",
          "alias": null,
          "platform": "time_pattern",
          "now": "2026-12-22T01:15:00.134610+01:00",
          "description": "time pattern"
         }
        }
       }
      ],
      "action/0": [
       {
        "path": "action/0",
        "timestamp": "2026-12-22T00:15:00.135483+00:00",
        "changed_variables": {
         "context": {
          "id": "01MADHKY16HBA5ABJKX93DC8WA",
          "parent_id": null,
          "user_id": null
         }
        },
        "result": {
         "params": {
          "domain": "switch",
          "service": "toggle",
          "service_data": {},
          "target": {
           "entity_id": [
            "switch.decorative_lights"
           ]
          }
         },
         "running_script": false
        }
       }
      ]
     },
     "config": {
      "id": "nh_decorative_lights_cycle",
      "alias": "Cycle decorative lights",
      "description": "Toggles the decorative lights every 15 minutes so the logboo…",
      "triggers": [
       {
        "trigger": "time_pattern",
        "minutes": "/15"
       }
      ],
      "actions": [
       {
        "action": "switch.toggle",
        "target": {
         "entity_id": "switch.decorative_lights"
        }
       }
      ],
      "mode": "single"
     },
     "blueprint_inputs": null,
     "context": {
      "id": "01MADHKY16HBA5ABJKX93DC8WA",
      "parent_id": null,
      "user_id": null
     }
    }
    """#)

    /// `trace/get` of a run with a delay of five seconds before its actions.
    static let delayed = value(#"""
    {
     "last_step": "action/3",
     "run_id": "ac40366c5ea4396332405b939a2388ad",
     "state": "stopped",
     "script_execution": "finished",
     "timestamp": {
      "start": "2026-12-21T23:50:03.631998+00:00",
      "finish": "2026-12-21T23:50:08.636560+00:00"
     },
     "domain": "automation",
     "item_id": "1700000000001",
     "trigger": "Home Assistant starting",
     "trace": {
      "trigger/0": [
       {
        "path": "trigger/0",
        "timestamp": "2026-12-21T23:50:03.632010+00:00",
        "changed_variables": {
         "trigger": {
          "id": "0",
          "idx": "0",
          "alias": null,
          "platform": "homeassistant",
          "event": "start",
          "description": "Home Assistant starting"
         }
        }
       }
      ],
      "action/0": [
       {
        "path": "action/0",
        "timestamp": "2026-12-21T23:50:03.632045+00:00",
        "changed_variables": {
         "context": {
          "id": "01MADG68KFGWFATSHYEWZQWXKB",
          "parent_id": null,
          "user_id": null
         }
        },
        "result": {
         "delay": 5.0,
         "done": true
        }
       }
      ],
      "action/1": [
       {
        "path": "action/1",
        "timestamp": "2026-12-21T23:50:08.634279+00:00",
        "result": {
         "params": {
          "domain": "device_tracker",
          "service": "see",
          "service_data": {
           "dev_id": "alex_phone",
           "host_name": "alex-phone",
           "gps": [
            52.33845,
            4.87201
           ],
           "gps_accuracy": 12,
           "battery": 64
          },
          "target": {}
         },
         "running_script": false
        }
       }
      ],
      "action/2": [
       {
        "path": "action/2",
        "timestamp": "2026-12-21T23:50:08.635537+00:00",
        "result": {
         "params": {
          "domain": "device_tracker",
          "service": "see",
          "service_data": {
           "dev_id": "sam_phone",
           "host_name": "sam-phone",
           "gps": [
            52.37312,
            4.89224
           ],
           "gps_accuracy": 8,
           "battery": 91
          },
          "target": {}
         },
         "running_script": false
        }
       }
      ],
      "action/3": [
       {
        "path": "action/3",
        "timestamp": "2026-12-21T23:50:08.635769+00:00",
        "result": {
         "params": {
          "domain": "device_tracker",
          "service": "see",
          "service_data": {
           "dev_id": "robin_phone",
           "host_name": "robin-phone",
           "gps": [
            52.36302,
            4.8816
           ],
           "gps_accuracy": 25,
           "battery": 23
          },
          "target": {}
         },
         "running_script": false
        }
       }
      ]
     },
     "config": {
      "id": "nh_place_people",
      "alias": "Place demo people on the map",
      "description": "Legacy device trackers lose their GPS after a restart; put A…",
      "triggers": [
       {
        "trigger": "homeassistant",
        "event": "start"
       }
      ],
      "actions": [
       {
        "delay": "00:00:05"
       },
       {
        "action": "device_tracker.see",
        "data": {
         "dev_id": "alex_phone",
         "host_name": "alex-phone",
         "gps": [
          52.33845,
          4.87201
         ],
         "gps_accuracy": 12,
         "battery": 64
        }
       },
       {
        "action": "device_tracker.see",
        "data": {
         "dev_id": "sam_phone",
         "host_name": "sam-phone",
         "gps": [
          52.37312,
          4.89224
         ],
         "gps_accuracy": 8,
         "battery": 91
        }
       },
       {
        "action": "device_tracker.see",
        "data": {
         "dev_id": "robin_phone",
         "host_name": "robin-phone",
         "gps": [
          52.36302,
          4.8816
         ],
         "gps_accuracy": 25,
         "battery": 23
        }
       }
      ]
     },
     "blueprint_inputs": null,
     "context": {
      "id": "01MADG68KFGWFATSHYEWZQWXKB",
      "parent_id": null,
      "user_id": null
     }
    }
    """#)
}
