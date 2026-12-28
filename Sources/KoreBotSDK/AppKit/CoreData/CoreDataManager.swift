//
//  CoreDataManager.swift
//  KoreBotSDKDemo
//
//  Created by developer@kore.com on 18/11/16.
//  Copyright © 2016 Kore Inc. All rights reserved.
//

import UIKit
import CoreData

class CoreDataManager: NSObject {
    // MaRK: - init
    override init() {
        super.init()
        self.initializeCoreDataStack()
    }
    
    // MARK: - initialize core data stack
    private func initializeCoreDataStack() {
        // Remove a database left behind by SDK versions that persisted chat data.
        // The current store is in-memory and must never reopen the legacy file.
        self.removeLegacyPersistentStoreFiles()
        // Remove upload copies that older SDK versions kept inside Documents.
        KAFileUtilities.removeLegacyUploadFolder()
        self.saveChanges()
    }
    
    // MARK: - Core Data Stack
    private lazy var managedObjectModel: NSManagedObjectModel = {
//#if SWIFT_PACKAGE
        let modelURL = Bundle.sdkModule.url(forResource: "DataModel", withExtension: "momd")!
//#else
//        let modelURL = Bundle.sdkModule.url(forResource: "DataModel", withExtension: "momd")!
//#endif
        return NSManagedObjectModel(contentsOf: modelURL)!
    }()
    
    private lazy var persistentStoreCoordinator: NSPersistentStoreCoordinator = {
        let coordinator = NSPersistentStoreCoordinator(managedObjectModel: self.managedObjectModel)
        let failureReason = "There was an error creating the in-memory chat store."
        do {
            try coordinator.addPersistentStore(ofType: NSInMemoryStoreType, configurationName: nil, at: nil, options: nil)
        } catch {
            var dict = [String: AnyObject]()
            dict[NSLocalizedDescriptionKey] = "Failed to initialize the in-memory chat store" as AnyObject?
            dict[NSLocalizedFailureReasonErrorKey] = failureReason as AnyObject?
            
            dict[NSUnderlyingErrorKey] = error as NSError
            let wrappedError = NSError(domain: "BOT_SDK_ERROR", code: 9999, userInfo: dict)
            NSLog("Unresolved error \(wrappedError), \(wrappedError.userInfo)")
        }
        
        return coordinator
    }()
    
    // MARK: - context's
    lazy var privateContext: NSManagedObjectContext = {
        let coordinator = self.persistentStoreCoordinator
        var privateContext = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        privateContext.persistentStoreCoordinator = coordinator
        return privateContext
    }()
    
    lazy var mainContext: NSManagedObjectContext = {
        let coordinator = self.persistentStoreCoordinator
        var mainContext = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        mainContext.parent = self.privateContext
        return mainContext
    }()
    
    lazy var workerContext: NSManagedObjectContext = {
        let coordinator = self.persistentStoreCoordinator
        var workerContext = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        workerContext.parent = self.mainContext
        return workerContext
    }()
    
    // MARK: - save changes
    func saveChanges () {
        // save mainContext
        if mainContext.hasChanges {
            do {
                try mainContext.save()
            } catch {
                let nserror = error as NSError
                NSLog("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
        
        // save privateContext
        if privateContext.hasChanges {
            do {
                try privateContext.save()
            } catch {
                let nserror = error as NSError
                NSLog("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
    
    // MARK: - helpers
    private func removeLegacyPersistentStoreFiles() {
        guard let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).last else {
            return
        }

        let storeURL = documentsDirectory.appendingPathComponent(".Bots.sqlite")
        let legacyStoreFiles = [
            storeURL,
            URL(fileURLWithPath: storeURL.path + "-wal"),
            URL(fileURLWithPath: storeURL.path + "-shm"),
            URL(fileURLWithPath: storeURL.path + "-journal")
        ]
        let fileManager = FileManager.default

        for fileURL in legacyStoreFiles where fileManager.fileExists(atPath: fileURL.path) {
            do {
                try fileManager.removeItem(at: fileURL)
            } catch {
                NSLog("Unable to remove legacy chat store file at %@: %@", fileURL.path, error.localizedDescription)
            }
        }
    }
}
