import Foundation

extension SystemPagesServerCall {
    /// `uploadBackup`: the file as a multipart form.
    static func uploadBackup(_ upload: BackupUpload) -> SystemPagesServerCall {
        var call = post(upload.path)
        call.upload = SystemPagesFileUpload(
            file: upload.file,
            fileName: upload.file.lastPathComponent,
            contentType: BackupUpload.contentType
        )
        return call
    }

    /// `changeMountOptions`: the storage the Supervisor's own backups go to, `null` for its disk.
    static func setDefaultBackupMount(_ name: String?) -> SystemPagesServerCall {
        machineSupervisor(
            "/mounts/options",
            method: "post",
            data: .object(["default_backup_mount": HADashboardValue(name)])
        )
    }
}
