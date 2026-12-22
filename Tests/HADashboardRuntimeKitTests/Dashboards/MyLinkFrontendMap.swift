import Foundation
@testable import HADashboardRuntimeKit

/// The frontend's map of My links as `getMyRedirects()` of `src/panels/my/ha-panel-my.ts` hands it
/// back (origin/dev b87f81a63b), one redirect a line:
/// `key|redirect|component|outside|params|optional_params`, a parameter as `name:type`.
enum MyLinkFrontendMap {
    static let lines: [String] = [
        "application_credentials|/config/application_credentials|||search:string?,sort:string?,direction:string?|",
        "tools_assist|/config/tools/assist||||",
        "tools_debug|/config/tools/debug||||",
        "tools_states|/config/tools/state|||search:string?,floor:string?,area:string?,area_match:string?,devi"
            + "ce:string?,device_match:string?,entity:string?,entity_match:string?,device_class:string?,device_clas"
            + "s_match:string?,domain:string?,domain_match:string?,entity_domain:string?,entity_domain_match:string"
            + "?,label:string?,label_match:string?,state:string?,state_match:string?,attribute:string?,open:string?"
            + ",view:string?,sort:string?,direction:string?,sidebar:string?,filters:string?,no_area:string?,no_devi"
            + "ce:string?,no_device_class:string?,no_label:string?|",
        "tools_action_history|/config/tools/action-history|logbook|||",
        "tools_actions|/config/tools/action||||",
        "tools_perform_action|/config/tools/action|||service:string|",
        "tools_template|/config/tools/template||||",
        "tools_events|/config/tools/event||||",
        "tools_statistics|/config/tools/statistics|||search:string?,sort:string?,direction:string?,group:string?|",
        "tools_yaml|/config/tools/yaml||||",
        "developer_assist|/config/tools/assist||||",
        "developer_debug|/config/tools/debug||||",
        "developer_states|/config/tools/state|||search:string?,floor:string?,area:string?,area_match:string?,"
            + "device:string?,device_match:string?,entity:string?,entity_match:string?,device_class:string?,device_"
            + "class_match:string?,domain:string?,domain_match:string?,entity_domain:string?,entity_domain_match:st"
            + "ring?,label:string?,label_match:string?,state:string?,state_match:string?,attribute:string?,open:str"
            + "ing?,view:string?,sort:string?,direction:string?,sidebar:string?,filters:string?,no_area:string?,no_"
            + "device:string?,no_device_class:string?,no_label:string?|",
        "developer_services|/config/tools/action||||",
        "developer_call_service|/config/tools/action|||service:string|",
        "developer_template|/config/tools/template||||",
        "developer_events|/config/tools/event||||",
        "developer_statistics|/config/tools/statistics||||",
        "server_controls|/config/tools/yaml||||",
        "calendar|/calendar|calendar||add_event:string?,entity_id:string?,summary:string?,start:string?,end:s"
            + "tring?,description:string?,location:string?,rrule:string?|",
        "todo|/todo|todo||add_item:string?,entity_id:string?,summary:string?,description:string?,due:string?|",
        "companion_app|#external-app-configuration||||",
        "config|/config/dashboard||||",
        "link|/config/cloud|cloud|||",
        "cloud|/config/cloud|cloud|||",
        "config_flow_start|/config/integrations/dashboard/add|||domain:string|",
        "brand|/config/integrations/dashboard/add|||brand:string|",
        "integration|/config/integrations/integration|||domain:string,search:string?|",
        "integrations|/config/integrations/dashboard|||search:string?,status:string?|",
        "config_mqtt|/config/mqtt|mqtt|||",
        "config_zha|/config/zha/dashboard|zha|||",
        "config_zwave_js|/config/zwave_js/dashboard|zwave_js|||",
        "config_matter|/config/matter/dashboard|matter|||",
        "config_thread|/config/thread|thread|||",
        "config_lorawan|/config/lorawan/overview|lorawan|||",
        "lorawan_devices|/config/lorawan/devices|lorawan||search:string?,sort:string?,direction:string?,group"
            + ":string?,connection:string?|",
        "add_zigbee_device|/config/zha/add|zha|||",
        "add_zwave_device|/config/zwave_js/add|zwave_js|||",
        "add_matter_device|/config/matter/add|matter|||",
        "bluetooth_advertisement_monitor|/config/bluetooth/advertisement-monitor|bluetooth||search:string?,so"
            + "rt:string?,direction:string?,group:string?|",
        "bluetooth_connection_monitor|/config/bluetooth/connection-monitor|bluetooth||search:string?,sort:str"
            + "ing?,direction:string?,group:string?|",
        "bluetooth_visualization|/config/bluetooth/visualization|bluetooth|||",
        "config_ai|/config/ai||||",
        "config_ai_task|/config/ai||||",
        "config_bluetooth|/config/bluetooth|bluetooth|||",
        "config_connectivity|/config/connectivity||||",
        "config_dhcp|/config/dhcp|dhcp||search:string?,sort:string?,direction:string?,group:string?|",
        "config_energy|/config/energy|energy|||",
        "config_infrared|/config/infrared||||",
        "config_modbus|/config/modbus|modbus|||",
        "config_radiofrequency|/config/radio-frequency|radio_frequency|||",
        "config_serial|/config/serial|usb|||",
        "config_ssdp|/config/ssdp|ssdp||search:string?,sort:string?,direction:string?,group:string?|",
        "config_zeroconf|/config/zeroconf|zeroconf||search:string?,sort:string?,direction:string?,group:string?|",
        "devices|/config/devices/dashboard|||search:string?,sort:string?,direction:string?,group:string?,stat"
            + "us:string?,floor:string?,area:string?,domain:string?,label:string?,config_entry:string?,sub_entry:st"
            + "ring?|",
        "entities|/config/entities|||search:string?,sort:string?,direction:string?,group:string?,status:strin"
            + "g?,floor:string?,area:string?,device:string?,device_class:string?,domain:string?,entity_domain:strin"
            + "g?,label:string?,assistants:string?,config_entry:string?,sub_entry:string?|",
        "labels|/config/labels|||search:string?,sort:string?,direction:string?|",
        "energy|/energy|energy|||",
        "areas|/config/areas/dashboard||||",
        "blueprint_import|/config/blueprint/dashboard/import|blueprint||blueprint_url:url|",
        "blueprints|/config/blueprint/dashboard|blueprint||search:string?,sort:string?,direction:string?,grou"
            + "p:string?|",
        "automations|/config/automation/dashboard|automation||search:string?,sort:string?,direction:string?,g"
            + "roup:string?,floor:string?,area:string?,device:string?,entity:string?,label:string?,category:string?"
            + ",assistants:string?,blueprint:string?|",
        "scenes|/config/scene/dashboard|scene||search:string?,sort:string?,direction:string?,group:string?,fl"
            + "oor:string?,area:string?,device:string?,entity:string?,label:string?,category:string?,assistants:str"
            + "ing?|",
        "scripts|/config/script/dashboard|script||search:string?,sort:string?,direction:string?,group:string?"
            + ",floor:string?,area:string?,device:string?,entity:string?,label:string?,category:string?,assistants:"
            + "string?,blueprint:string?|",
        "helpers|/config/helpers|||search:string?,sort:string?,direction:string?,group:string?,floor:string?,"
            + "area:string?,device:string?,label:string?,category:string?,assistants:string?|",
        "labs|/config/labs|||domain:string?,preview_feature:string?|",
        "tags|/config/tags|tag||search:string?,sort:string?,direction:string?|",
        "voice_assistants|/config/voice-assistants||||",
        "lovelace_dashboards|/config/lovelace/dashboards|lovelace||search:string?,sort:string?,direction:stri"
            + "ng?,group:string?|",
        "lovelace_resources|/config/lovelace/resources|lovelace||search:string?,sort:string?,direction:string?|",
        "oauth|/auth/external/callback||outside|error:string?,code:string?,state:string|",
        "people|/config/person|person|||",
        "zones|/config/zone|zone|||",
        "users|/config/users|||search:string?,sort:string?,direction:string?,group:string?|",
        "general|/config/general||||",
        "logs|/config/logs|||provider:string?,search:string?,integration:string?,level:string?,raw:string?|",
        "repairs|/config/repairs|repairs|||",
        "info|/config/info||||",
        "system_health|/config/repairs?dialog=system-health||||",
        "hardware|/config/hardware||||",
        "storage|/config/storage||||",
        "network|/config/network||||",
        "analytics|/config/analytics||||",
        "updates|/config/updates||||",
        "system_dashboard|/config/system||||",
        "customize|/config/dashboard||||",
        "profile_security|/profile/security||||",
        "profile_preferences|/profile/preferences||||",
        "profile_localization|/profile/localization||||",
        "profile_browser|/profile/browser||||",
        "profile|/profile||||",
        "logbook|/logbook|logbook|||",
        "history|/history|history|||",
        "maintenance|/maintenance||||",
        "overview|/home/overview||||",
        "climate|/climate||||",
        "lights|/light||||",
        "security|/security||||",
        "media_browser|/media-browser|media_source|||",
        "backup_list|/config/backup/backups|backup||search:string?,sort:string?,direction:string?,group:strin"
            + "g?,type:string?,location:string?|",
        "backup_config|/config/backup/settings|backup|||",
        "backup|/config/backup|backup|||",
        "supervisor_snapshots|/config/backup|backup|||",
        "supervisor_backups|/config/backup|backup|||",
        "supervisor_system|/config/system||||",
        "supervisor_logs|/config/logs?provider=supervisor||||",
        "supervisor_info|/config/info||||",
        "supervisor_store|/config/apps/available|hassio|||",
        "supervisor_apps|/config/apps|hassio|||",
        "supervisor_addons|/config/apps|hassio|||",
        "supervisor|/config/apps|hassio|||",
        "supervisor_app|/config/app|hassio||app:string|repository_url:url",
        "supervisor_addon|/config/app|hassio||addon:string|repository_url:url",
        "supervisor_add_addon_repository|/config/apps/available|hassio||repository_url:url|",
        "hacs_repository|/marketplace/_my_redirect/hacs_repository|marketplace||owner:string,repository:strin"
            + "g,category:string?|",
        "marketplace_repository|/marketplace/_my_redirect/marketplace_repository|marketplace||owner:string,re"
            + "pository:string,category:string?|",
        "marketplace_discover|/marketplace/discover|marketplace|||",
        "marketplace_browse|/marketplace/browse|marketplace||search:string?,type:string?,status:string?,sourc"
            + "e:string?,integration_category:string?,connectivity:string?,sort:string?,direction:string?,group:str"
            + "ing?|",
        "marketplace_installed|/marketplace/installed|marketplace||search:string?,type:string?,status:string?"
            + ",source:string?,integration_category:string?,connectivity:string?,sort:string?,direction:string?,gro"
            + "up:string?|",
        "marketplace_repositories|/marketplace/repositories|marketplace|||",
    ]

    /// A redirect written the same way.
    static func line(_ redirect: MyLinkRedirect) -> String {
        func list(_ parameters: [MyLinkParameter]) -> String {
            parameters.map { "\($0.name):\($0.type.rawValue)" }.joined(separator: ",")
        }
        return [
            redirect.key,
            redirect.redirect,
            redirect.component ?? "",
            redirect.leavesFrontend ? "outside" : "",
            list(redirect.params),
            list(redirect.optionalParams),
        ].joined(separator: "|")
    }
}
