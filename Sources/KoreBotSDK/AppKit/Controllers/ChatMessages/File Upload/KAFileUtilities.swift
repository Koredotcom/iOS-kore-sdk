//
//  KAFileUtilities.swift
//  KoraSDK
//
//  Created by Srinivas Vasadi on 24/04/18.
//  Copyright © 2018 Srinivas Vasadi. All rights reserved.
//

import UIKit
import Photos

public class KAFileUtilities: NSObject {
    // properties
    var koraContainerPath: String = ""
    let fileManager: FileManager = FileManager.default
    public static var instance: KAFileUtilities!

    // MARK:- datastore manager shared instance
    @objc public static let shared: KAFileUtilities = {
        if (instance == nil) {
            instance = KAFileUtilities()
        }
        return instance
    }()
    
    // MARK: - init
    override init() {
        super.init()
        setKoraContainerURL()
    }
    
    // MARK: - add kora cache directories
    func setKoraContainerURL() { //kk
        // Keep copies of files picked for upload in the app's Caches folder,
        // which is not included in device backups.
        guard let cachesUrl = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first else {
            return
        }

        koraContainerPath = cachesUrl.appendingPathComponent("Kora").path
        if (FileManager.default.fileExists(atPath: "\(koraContainerPath)/\(KAAsset.attachment.folder)") == false) {
            _ = addDirectory(name: KAAsset.image.folder, atDirectoryPath: koraContainerPath)
            _ = addDirectory(name: KAAsset.video.folder, atDirectoryPath: koraContainerPath)
            _ = addDirectory(name: KAAsset.audio.folder, atDirectoryPath: koraContainerPath)
            _ = addDirectory(name: KAAsset.attachment.folder, atDirectoryPath: koraContainerPath)
        }
    }
    
    /// Deletes `Documents/Library/Caches/Kora`, where SDK 6.0.4 and older kept
    /// copies of files picked for upload. Being inside Documents, it was included
    /// in device backups. The empty `Library/Caches` and `Library` folders the SDK
    /// created above it are removed too; anything the app keeps there is left alone.
    static func removeLegacyUploadFolder() {
        let fileManager = FileManager.default
        guard let documentsUrl = fileManager.urls(for: .documentDirectory, in: .userDomainMask).last else {
            return
        }
        let libraryUrl = documentsUrl.appendingPathComponent("Library")
        let cachesUrl = libraryUrl.appendingPathComponent("Caches")
        let koraUrl = cachesUrl.appendingPathComponent("Kora")
        guard fileManager.fileExists(atPath: koraUrl.path) else {
            return
        }
        do {
            try fileManager.removeItem(at: koraUrl)
        } catch {
            NSLog("Unable to remove legacy upload folder at %@: %@", koraUrl.path, error.localizedDescription)
            return
        }
        for folderUrl in [cachesUrl, libraryUrl] {
            guard let contents = try? fileManager.contentsOfDirectory(atPath: folderUrl.path), contents.isEmpty else {
                return
            }
            try? fileManager.removeItem(at: folderUrl)
        }
    }
    
    // MARK: -
    func addDirectory(name directoryName: String?, atDirectoryPath directoryPath: String?) -> Bool {
        let directoryPath = "\(directoryPath ?? "")/\(directoryName ?? "")"
        if (FileManager.default.fileExists(atPath: directoryPath) == false) {
            do {
                try self.fileManager.createDirectory(atPath: directoryPath, withIntermediateDirectories: true, attributes: nil)
                return true
            } catch {
                print("Problem creating directory [\(error.localizedDescription)]")
                return false
            }
        } else {
            return false
        }
    }
    
    // MARK: -
    func createThumbnailImage(for asset: PHAsset, with fileName: String, size: CGFloat) {
        let retinaScale = UIScreen.main.scale
        let retinaSquare = CGSize(width: size * retinaScale, height: size * retinaScale)
        let cropSizeLength = min(asset.pixelWidth, asset.pixelHeight)
        let square = CGRect(x: 0, y: 0, width: CGFloat(cropSizeLength), height: CGFloat(cropSizeLength))
        let cropRect = square.applying(CGAffineTransform(scaleX: 1.0/CGFloat(asset.pixelWidth), y: 1.0/CGFloat(asset.pixelHeight)))
        
        let manager = PHImageManager.default()
        let options = PHImageRequestOptions()
        var thumbnail = UIImage()
        
        options.isSynchronous = true
        options.deliveryMode = .highQualityFormat
        options.resizeMode = .exact
        options.normalizedCropRect = cropRect
        
        manager.requestImage(for: asset, targetSize: retinaSquare, contentMode: .aspectFit, options: options, resultHandler: { [unowned self] (result, info) -> Void in
            thumbnail = result!
            let filePath = self.thumbnailPath(for: fileName, ofType: KAAsset.image.fileType)
            print(filePath)
            _ = self.save(thumbnail, toFilePath: filePath, fileType: KAAsset.image.fileType, compressionQuality: 1.0)
        })
    }
    
    func save(_ image: UIImage, toFilePath filePath: String, fileType: String, compressionQuality compression: CGFloat) -> Bool {
        if let imageData = image.jpegData(compressionQuality: compression) {
            if FileManager.default.fileExists(atPath: filePath) {
                do {
                    try FileManager.default.removeItem(atPath: filePath)
                } catch {
                    print("Error removing file:\((error.localizedDescription))")
                }
            }
            if FileManager.default.createFile(atPath: filePath, contents: imageData, attributes: nil) {
                return true
            }
        }
        return false
    }
    
    public func save(_ assetUrl: URL, to filePath: String, fileType: String) -> Bool {
        do {
            if fileManager.fileExists(atPath: filePath) {
                try fileManager.removeItem(atPath: filePath)
            }
            print(assetUrl.path, filePath)

            try fileManager.copyItem(atPath: assetUrl.path, toPath: filePath)
            print(filePath)
            return true
        } catch {
            print("Error removing file:\((error.localizedDescription))")
            return false
        }
    }
    
    // MARK: -
    public func getUUID(for fileType: String) -> String {
        var fileName: String = ""
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMdd'_'HHmmssSSS"
        switch fileType {
        case KAAsset.audio.fileType:
            fileName = "A_\(dateFormatter.string(from: Date()))"
        case KAAsset.image.fileType:
            fileName = "I_\(dateFormatter.string(from: Date()))"
        case KAAsset.video.fileType:
            fileName = "V_\(dateFormatter.string(from: Date()))"
        default:
            fileName = "AT_\(dateFormatter.string(from: Date()))"
        }
        return fileName
    }
    
    public func path(for fileName: String, of fileType: String, with fileExtension: String) -> String {
        print(fileName)
        let fileNameWithExtn = self.fileName(for: fileName, of: fileType, with: fileExtension)
        switch fileType {
        case KAAsset.audio.fileType:
            return "\(koraContainerPath)/\(KAAsset.audio.folder)/\(fileNameWithExtn)"
        case KAAsset.image.fileType:
            return "\(koraContainerPath)/\(KAAsset.image.folder)/\(fileNameWithExtn)"
        case KAAsset.video.fileType:
            return "\(koraContainerPath)/\(KAAsset.video.folder)/\(fileNameWithExtn)"
        default:
            return "\(koraContainerPath)/\(KAAsset.attachment.folder)/\(fileNameWithExtn)"
        }
    }
    
    public func thumbnailPath(for fileName: String, ofType fileType: String) -> String {
        let fileNameWithExtn = self.thumbnailFileName(for: "\(fileName)_thumbnail", withFileType: fileType)
        switch fileType {
        case KAAsset.audio.fileType:
            return "\(koraContainerPath)/\(KAAsset.audio.folder)/\(fileNameWithExtn)"
        case KAAsset.image.fileType:
            return "\(koraContainerPath)/\(KAAsset.image.folder)/\(fileNameWithExtn)"
        case KAAsset.video.fileType:
            return "\(koraContainerPath)/\(KAAsset.video.folder)/\(fileNameWithExtn)"
        default:
            return "\(koraContainerPath)/\(KAAsset.attachment.folder)/\(fileNameWithExtn)"
        }
    }
    
    public func thumbnailFileName(for itemName: String, withFileType fileType: String) -> String {
        switch fileType {
        case KAAsset.audio.fileType:
            return "\(itemName).\(KAAsset.audio.thumbnailExtension)"
        case KAAsset.image.fileType:
            return"\(itemName).\(KAAsset.image.thumbnailExtension)"
        case KAAsset.video.fileType:
            return "\(itemName).\(KAAsset.video.thumbnailExtension)"
        default:
            return"\(itemName).\(KAAsset.attachment.fileExtension)"
        }
    }
    
    public func fileName(for itemName: String, of fileType: String, with fileExtension: String) -> String {
        switch fileType {
        case KAAsset.audio.fileType:
            return "\(itemName).\(KAAsset.video.fileExtension)"
        case KAAsset.image.fileType:
            return"\(itemName).\(KAAsset.image.fileExtension)"
        case KAAsset.video.fileType:
            return "\(itemName).\(KAAsset.video.fileExtension)"
        default:
            return"\(itemName).\(fileExtension)"
        }
    }
    
    public func fileSize(with size: UInt64) -> String {
        return ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: ByteCountFormatter.CountStyle.file)
    }
    
    public func sizeForItem(at filePath: String) -> UInt64 {
        let fileManager = FileManager.default
        guard fileManager.fileExists(atPath: filePath),
            let attributes = try? FileManager.default.attributesOfItem(atPath: filePath),
            let fileSize = attributes[FileAttributeKey.size] as? UInt64 else {
                return 0
        }
        
        return fileSize
    }
    
    // MARK: -
    public func doesFileExist(onDevice fileName: String, fileSize: UInt64, fileId: String, withFileType fileType: String) -> [String: Any] {
        var filePath: String!
        switch fileType {
        case KAAsset.audio.fileType:
            filePath = self.path(for: fileName, of: fileType, with: "")
        case KAAsset.image.fileType:
            filePath = self.path(for: fileName, of: fileType, with: "")
        case KAAsset.video.fileType:
            filePath = self.path(for: fileName, of: fileType, with: "")
        default:
            filePath = self.path(for: fileName, of: fileType, with: "")
        }
        
        var downloadStatus: KAAssetDownloadStatus = .notDownloaded
        if filePath.count > 0 {
            if FileManager.default.fileExists(atPath: filePath) {
                downloadStatus = self.assetDownloadStatus(with: fileName, of: fileSize, at: filePath, of: fileType)
                return ["filePath": filePath, "fileStatus": downloadStatus]
            }
        }
        if fileSize <= 0 {
            downloadStatus = .unknown
            return ["filePath": "", "fileStatus": downloadStatus]
        }
        return ["filePath": "", "fileStatus": downloadStatus]
    }
    
    func assetDownloadStatus(with fileName: String, of fileSize: UInt64, at filePath: String, of fileType: String) -> KAAssetDownloadStatus {
        do  {
            let attributes = try FileManager.default.attributesOfItem(atPath: filePath)
            let actualSize = attributes[FileAttributeKey.size] as! UInt64

            if fileSize == actualSize {
                return .completed
            } else if fileSize > actualSize {
                print("KREComponent Partially Downloaded(%d/%d)\n Waiting Till Downloaded", actualSize, fileSize)
                return .partial
            } else if actualSize == 0 {
                return .notDownloaded
            } else if fileSize == 0 && actualSize > 0 {
                if (fileType == KAAsset.image.fileType) {
                    if UIImage(contentsOfFile: filePath) != nil {
                        return .completed
                    }
                } else if (fileType == "video") || (fileType == "audio") {
                    let componentAsset = AVAsset(url: URL(fileURLWithPath: filePath))
                    if CMTimeGetSeconds(componentAsset.duration) > 0.0 {
                        return .completed
                    }
                } else if (fileType == "attachment") {
                    let file = FileHandle(forReadingAtPath: filePath)
                    if file != nil {
                        return .completed
                    }
                }
            }
            return .unknown
        } catch {
            return .unknown
        }
    }
}

// MARK: - UIImage Utilities
extension UIImage {
    func resizedImage(to destinationSize: CGSize) -> UIImage? {
        // the below values are regardless of orientation : for UIImages from Camera, width>height (landscape)
        let sourceSize = CGSize(width: self.size.width, height: self.size.height)
        if sourceSize.equalTo(destinationSize) {
            return self
        }
        var dstSize = destinationSize
        let scaleRatio: CGFloat = destinationSize.width / sourceSize.width
        let orient: UIImage.Orientation = imageOrientation
        var transform: CGAffineTransform = .identity
        switch orient {
        case .up:
            //EXIF = 1
            transform = .identity
            break
        case .upMirrored:
            //EXIF = 2
            transform = CGAffineTransform(translationX: sourceSize.width, y: 0.0)
            transform = transform.scaledBy(x: -1.0, y: 1.0)
            break
        case .down:
            //EXIF = 3
            transform = CGAffineTransform(translationX: sourceSize.width, y: sourceSize.height)
            transform = transform.rotated(by: .pi)
            break
        case .downMirrored:
            //EXIF = 4
            transform = CGAffineTransform(translationX: 0.0, y: sourceSize.height)
            transform = transform.scaledBy(x: 1.0, y: -1.0)
            break
        case .leftMirrored:
            //EXIF = 5
            dstSize = CGSize(width: dstSize.height, height: dstSize.width)
            transform = CGAffineTransform(translationX: sourceSize.height, y: sourceSize.width)
            transform = transform.scaledBy(x: -1.0, y: 1.0)
            transform = transform.rotated(by: CGFloat(3.0 * Double.pi/2))
            break
        case .left:
            //EXIF = 6
            dstSize = CGSize(width: dstSize.height, height: dstSize.width)
            transform = CGAffineTransform(translationX: 0.0, y: sourceSize.width)
            transform = transform.rotated(by: CGFloat(3.0 * Double.pi/2))
            break
        case .rightMirrored:
            //EXIF = 7
            dstSize = CGSize(width: dstSize.height, height: dstSize.width)
            transform = CGAffineTransform(scaleX: -1.0, y: 1.0)
            transform = transform.rotated(by: CGFloat(Double.pi/2))
            break
        case .right:
            //EXIF = 8
            dstSize = CGSize(width: dstSize.height, height: dstSize.width)
            transform = CGAffineTransform(translationX: sourceSize.height, y: 0.0)
            transform = transform.rotated(by: CGFloat(Double.pi/2))
            break
        }
        /////////////////////////////////////////////////////////////////////////////
        // The actual resize: draw the image on a new context, applying a transform matrix
        UIGraphicsBeginImageContextWithOptions(dstSize, false, scale)
        let context = UIGraphicsGetCurrentContext()
        if context == nil {
            return nil
        }
        if orient == .right || orient == .left {
            context?.scaleBy(x: -scaleRatio, y: scaleRatio)
            context?.translateBy(x: -sourceSize.height, y: 0)
        } else {
            context?.scaleBy(x: scaleRatio, y: -scaleRatio)
            context?.translateBy(x: 0, y: -sourceSize.height)
        }
        context?.concatenate(transform)
        // we use sourceSize (and not dstSize) as the size to specify is in user space (and we use the CTM to apply a scaleRatio)
        context?.draw(cgImage!, in: CGRect(x: 0, y: 0, width: sourceSize.width, height: sourceSize.height))
        let resizedImage: UIImage? = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return resizedImage
    }
    
    func resizedImageToFit(in boundingSize: CGSize, scaleIfSmaller scale: Bool) -> UIImage? {
        // get the image size (independant of imageOrientation)
        let sourceSize = CGSize(width: self.size.width, height: self.size.height)
        // not equivalent to self.size (which depends on the imageOrientation)!
        // adjust boundingSize to make it independant on imageOrientation too for farther computations
        let orient: UIImage.Orientation = imageOrientation
        var size: CGSize = boundingSize
        switch orient {
        case .left, .right, .leftMirrored, .rightMirrored:
            size = CGSize(width: boundingSize.height, height: boundingSize.width)
            break
        default:
            // NOP
            break
        }
        // Compute the target CGRect in order to keep aspect-ratio
        var dstSize: CGSize
        if !scale && (sourceSize.width < size.width) && (sourceSize.height < size.height) {
            //NSLog(@"Image is smaller, and we asked not to scale it in this case (scaleIfSmaller:NO)");
            dstSize = sourceSize
            // no resize (we could directly return 'self' here, but we draw the image anyway to take image orientation into account)
        } else {
            let wRatio: CGFloat = size.width / sourceSize.width
            let hRatio: CGFloat = size.height / sourceSize.height
            if wRatio < hRatio {
                // print("Width imposed, Height scaled ; ratio = %f",wRatio);
                dstSize = CGSize(width: size.width, height: CGFloat(sourceSize.height * wRatio))
            } else {
                // print("Height imposed, Width scaled ; ratio = %f",hRatio);
                dstSize = CGSize(width: CGFloat(sourceSize.width * hRatio), height: size.height)
            }
        }
        return resizedImage(to: dstSize)
    }
    
    // MARK: - UIImage Utilities
    func resize(_ image: UIImage?, withAntialiasing shouldAntialias: Bool, to targetSize: CGSize) -> UIImage? {
        let targetRect = CGRect(x: 0, y: 0, width: targetSize.width, height: targetSize.height)
        UIGraphicsBeginImageContextWithOptions(targetSize, false, 0)
        let context = UIGraphicsGetCurrentContext()
        context?.setShouldAntialias(shouldAntialias)
        context?.interpolationQuality = .high
        let flipVerticalTransform = CGAffineTransform(a: 1, b: 0, c: 0, d: -1, tx: 0, ty: targetSize.height)
        context?.concatenate(flipVerticalTransform)
        context?.draw(cgImage!, in: targetRect)
        let resizedImageRef = context!.makeImage()
        let resizedImage = UIImage(cgImage: resizedImageRef!)
        UIGraphicsEndImageContext()
        return resizedImage
    }
    
    // MARK: - crop image to rect
    public func crop(to rect: CGRect) -> UIImage {
        UIGraphicsBeginImageContextWithOptions(rect.size, false, self.scale)
        
        self.draw(in: CGRect(x: -rect.origin.x, y: -rect.origin.y, width: self.size.width, height: self.size.height))
        
        let croppedImage = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        
        return croppedImage
    }
    
    // MARK: - rotate image by radians
    public func rotate(radians: CGFloat) -> UIImage {
        let rotatedSize = CGRect(origin: .zero, size: size).applying(CGAffineTransform(rotationAngle: CGFloat(radians))).integral.size
        UIGraphicsBeginImageContext(rotatedSize)
        if let context = UIGraphicsGetCurrentContext() {
            let origin = CGPoint(x: rotatedSize.width / 2.0, y: rotatedSize.height / 2.0)
            context.translateBy(x: origin.x, y: origin.y)
            context.rotate(by: radians)
            draw(in: CGRect(x: -origin.y, y: -origin.x, width: size.width, height: size.height))
            let rotatedImage = UIGraphicsGetImageFromCurrentImageContext()
            UIGraphicsEndImageContext()

            return rotatedImage ?? self
        }
        
        return self
    }
}


// MARK: - Downloads saved by SDK 6.0.3 and older

/// Finds the chat downloads that SDK 6.0.3 and older saved in the top level of
/// the app's Documents folder. Those versions named the files:
/// - PDF and other file-template downloads: `<name from URL><Unix time>.<ext>`
///   (the first versions used `downloand<Unix time>.pdf`)
/// - videos saved from the video menu: `<Unix time><last part of URL>`
/// - audio: `<last part of URL>`. Nothing marks these names, so audio is not found.
///
/// The Unix time is the moment the download started. A file matches only if:
/// - its name has one of the shapes above, with a letter right next to the
///   10-digit time (so `IMG_1700000000.jpg` and `1700000000123.jpg` don't match), and
/// - it was created within an hour after that time.
/// A file whose creation date has changed, for example after a restore from a
/// backup, is not found. Finding too few files is preferred to deleting an app file.
enum LegacyChatDownloads {
    private static let timestampLength = 10
    private static let maxDownloadDuration: TimeInterval = 60 * 60
    private static let clockTolerance: TimeInterval = 5
    private static let resourceKeys: Set<URLResourceKey> = [.isRegularFileKey, .creationDateKey]

    static func find() -> [URL] {
        let fileManager = FileManager.default
        guard let documentsUrl = fileManager.urls(for: .documentDirectory, in: .userDomainMask).last,
              let contents = try? fileManager.contentsOfDirectory(at: documentsUrl, includingPropertiesForKeys: Array(resourceKeys), options: [.skipsHiddenFiles]) else {
            return []
        }
        return contents.filter(isLegacyDownload)
    }

    /// Deletes the files `find()` returns that `shouldRemove` accepts, and returns those deleted.
    static func remove(where shouldRemove: (URL) -> Bool) -> [URL] {
        var removed: [URL] = []
        for fileUrl in find() where shouldRemove(fileUrl) {
            do {
                try FileManager.default.removeItem(at: fileUrl)
                removed.append(fileUrl)
            } catch {
                NSLog("Unable to remove legacy chat download at %@: %@", fileUrl.path, error.localizedDescription)
            }
        }
        return removed
    }

    private static func isLegacyDownload(_ fileUrl: URL) -> Bool {
        guard let values = try? fileUrl.resourceValues(forKeys: resourceKeys),
              values.isRegularFile == true,
              let creationDate = values.creationDate else {
            return false
        }
        let name = fileUrl.lastPathComponent
        let downloadTimes = [fileTemplateDownloadTime(in: name), videoDownloadTime(in: name)].compactMap { $0 }
        return downloadTimes.contains { downloadTime in
            let elapsed = creationDate.timeIntervalSince1970 - downloadTime
            return elapsed >= -clockTolerance && elapsed <= maxDownloadDuration
        }
    }

    /// `<name from URL><Unix time>.<ext>`: the time ends the name, before the extension.
    private static func fileTemplateDownloadTime(in name: String) -> TimeInterval? {
        let nsName = name as NSString
        let stem = nsName.deletingPathExtension
        guard !nsName.pathExtension.isEmpty, stem.count > timestampLength,
              stem.dropLast(timestampLength).last?.isLetter == true else {
            return nil
        }
        return unixTime(stem.suffix(timestampLength))
    }

    /// `<Unix time><last part of URL>`: the time starts the name.
    private static func videoDownloadTime(in name: String) -> TimeInterval? {
        guard name.count > timestampLength,
              name.dropFirst(timestampLength).first?.isLetter == true else {
            return nil
        }
        return unixTime(name.prefix(timestampLength))
    }

    private static func unixTime(_ digits: Substring) -> TimeInterval? {
        guard digits.allSatisfy({ ("0"..."9").contains($0) }) else {
            return nil
        }
        return TimeInterval(String(digits))
    }
}
