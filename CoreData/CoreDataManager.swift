import Foundation
import CoreData

/// Generic CoreData manager for handling database operations
/// Provides thread-safe CRUD operations and batch processing
///
/// Usage:
/// ```swift
/// let manager = CoreDataManager.shared
/// try await manager.save(context: context)
/// ```

final class CoreDataManager {
    
    // MARK: - Singleton
    
    static let shared = CoreDataManager()
    
    // MARK: - Core Data Stack
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "YourAppName")
        
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Unable to load persistent stores: \(error)")
            }
        }
        
        // Automatic merging of changes
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        return container
    }()
    
    // MARK: - Contexts
    
    var viewContext: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    /// Creates a background context for async operations
    func newBackgroundContext() -> NSManagedObjectContext {
        return persistentContainer.newBackgroundContext()
    }
    
    // MARK: - CRUD Operations
    
    /// Saves changes in the given context
    func save(context: NSManagedObjectContext) throws {
        guard context.hasChanges else { return }
        
        do {
            try context.save()
        } catch {
            print("Failed to save context: \(error)")
            throw CoreDataError.saveFailed(error)
        }
    }
    
    /// Saves changes asynchronously
    func saveAsync(context: NSManagedObjectContext) async throws {
        guard context.hasChanges else { return }
        
        try await context.perform {
            do {
                try context.save()
            } catch {
                print("Failed to save context: \(error)")
                throw CoreDataError.saveFailed(error)
            }
        }
    }
    
    /// Fetches entities with the given predicate and sort descriptors
    func fetch<T: NSManagedObject>(
        entityType: T.Type,
        predicate: NSPredicate? = nil,
        sortDescriptors: [NSSortDescriptor]? = nil,
        context: NSManagedObjectContext? = nil
    ) throws -> [T] {
        let fetchRequest = NSFetchRequest<T>(entityName: String(describing: T.self))
        fetchRequest.predicate = predicate
        fetchRequest.sortDescriptors = sortDescriptors
        
        let context = context ?? viewContext
        
        do {
            return try context.fetch(fetchRequest)
        } catch {
            print("Failed to fetch entities: \(error)")
            throw CoreDataError.fetchFailed(error)
        }
    }
    
    /// Fetches entities asynchronously
    func fetchAsync<T: NSManagedObject>(
        entityType: T.Type,
        predicate: NSPredicate? = nil,
        sortDescriptors: [NSSortDescriptor]? = nil,
        context: NSManagedObjectContext? = nil
    ) async throws -> [T] {
        let context = context ?? viewContext
        
        return try await context.perform {
            let fetchRequest = NSFetchRequest<T>(entityName: String(describing: T.self))
            fetchRequest.predicate = predicate
            fetchRequest.sortDescriptors = sortDescriptors
            
            do {
                return try context.fetch(fetchRequest)
            } catch {
                print("Failed to fetch entities: \(error)")
                throw CoreDataError.fetchFailed(error)
            }
        }
    }
    
    /// Counts entities matching the given predicate
    func count<T: NSManagedObject>(
        entityType: T.Type,
        predicate: NSPredicate? = nil,
        context: NSManagedObjectContext? = nil
    ) throws -> Int {
        let fetchRequest = NSFetchRequest<T>(entityName: String(describing: T.self))
        fetchRequest.predicate = predicate
        
        let context = context ?? viewContext
        
        do {
            return try context.count(for: fetchRequest)
        } catch {
            print("Failed to count entities: \(error)")
            throw CoreDataError.countFailed(error)
        }
    }
    
    /// Deletes the given object
    func delete(object: NSManagedObject, context: NSManagedObjectContext? = nil) throws {
        let context = context ?? viewContext
        context.delete(object)
        try save(context: context)
    }
    
    /// Deletes all entities of the given type
    func deleteAll<T: NSManagedObject>(
        entityType: T.Type,
        context: NSManagedObjectContext? = nil
    ) throws {
        let context = context ?? viewContext
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: String(describing: T.self))
        let batchDeleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            try context.execute(batchDeleteRequest)
            try save(context: context)
        } catch {
            print("Failed to delete all entities: \(error)")
            throw CoreDataError.deleteFailed(error)
        }
    }
    
    /// Batch insert objects
    func batchInsert<T: NSManagedObject>(
        entityType: T.Type,
        objects: [[String: Any]],
        context: NSManagedObjectContext? = nil
    ) throws {
        let context = context ?? viewContext
        let batchInsertRequest = NSBatchInsertRequest(
            entityName: String(describing: T.self),
            objects: objects
        )
        
        do {
            try context.execute(batchInsertRequest)
            try save(context: context)
        } catch {
            print("Failed to batch insert: \(error)")
            throw CoreDataError.batchInsertFailed(error)
        }
    }
    
    // MARK: - Helper Methods
    
    /// Performs operations in a background context
    func performBackgroundTask(_ block: @escaping (NSManagedObjectContext) -> Void) {
        persistentContainer.performBackgroundTask(block)
    }
    
    /// Resets all data (for development/testing)
    func resetAllData() throws {
        let entities = persistentContainer.managedObjectModel.entities
        
        for entity in entities {
            if let entityName = entity.name {
                let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
                let batchDeleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
                
                do {
                    try viewContext.execute(batchDeleteRequest)
                } catch {
                    print("Failed to reset \(entityName): \(error)")
                }
            }
        }
        
        try save(context: viewContext)
    }
}

// MARK: - Core Data Errors

enum CoreDataError: LocalizedError {
    case saveFailed(Error)
    case fetchFailed(Error)
    case countFailed(Error)
    case deleteFailed(Error)
    case batchInsertFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .saveFailed(let error):
            return "Failed to save: \(error.localizedDescription)"
        case .fetchFailed(let error):
            return "Failed to fetch: \(error.localizedDescription)"
        case .countFailed(let error):
            return "Failed to count: \(error.localizedDescription)"
        case .deleteFailed(let error):
            return "Failed to delete: \(error.localizedDescription)"
        case .batchInsertFailed(let error):
            return "Failed to batch insert: \(error.localizedDescription)"
        }
    }
}

// MARK: - Usage Examples

/*
 
 // Example 1: Fetch all entities
 do {
     let users: [UserEntity] = try CoreDataManager.shared.fetch(
         entityType: UserEntity.self
     )
     print("Fetched \(users.count) users")
 } catch {
     print("Error: \(error.localizedDescription)")
 }
 
 // Example 2: Fetch with predicate and sorting
 let predicate = NSPredicate(format: "name CONTAINS[cd] %@", "John")
 let sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]
 
 do {
     let users: [UserEntity] = try CoreDataManager.shared.fetch(
         entityType: UserEntity.self,
         predicate: predicate,
         sortDescriptors: sortDescriptors
     )
     print("Found \(users.count) users named John")
 } catch {
     print("Error: \(error.localizedDescription)")
 }
 
 // Example 3: Create and save
 let context = CoreDataManager.shared.viewContext
 let newUser = UserEntity(context: context)
 newUser.id = UUID()
 newUser.name = "John Doe"
 newUser.email = "john@example.com"
 
 do {
     try CoreDataManager.shared.save(context: context)
     print("User saved successfully")
 } catch {
     print("Error: \(error.localizedDescription)")
 }
 
 // Example 4: Async fetch
 Task {
     do {
         let users: [UserEntity] = try await CoreDataManager.shared.fetchAsync(
             entityType: UserEntity.self
         )
         print("Async fetched \(users.count) users")
     } catch {
         print("Error: \(error.localizedDescription)")
     }
 }
 
 // Example 5: Background operation
 CoreDataManager.shared.performBackgroundTask { context in
     let newUser = UserEntity(context: context)
     newUser.id = UUID()
     newUser.name = "Background User"
     
     do {
         try context.save()
         print("Background save successful")
     } catch {
         print("Background save failed: \(error)")
     }
 }
 
 // Example 6: Count entities
 do {
     let count = try CoreDataManager.shared.count(
         entityType: UserEntity.self,
         predicate: NSPredicate(format: "isActive == true")
     )
     print("Active users: \(count)")
 } catch {
     print("Error: \(error.localizedDescription)")
 }
 
 // Example 7: Delete entity
 if let user = users.first {
     do {
         try CoreDataManager.shared.delete(object: user)
         print("User deleted")
     } catch {
         print("Error: \(error.localizedDescription)")
     }
 }
 
 // Example 8: Delete all entities
 do {
     try CoreDataManager.shared.deleteAll(entityType: UserEntity.self)
     print("All users deleted")
 } catch {
     print("Error: \(error.localizedDescription)")
 }
 
 */
