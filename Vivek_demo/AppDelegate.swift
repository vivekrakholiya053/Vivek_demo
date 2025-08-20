//
//  AppDelegate.swift
//  Vivek_demo
//
//  Created by DREAMWORLD on 01/07/25.
//

import UIKit
import CoreData
import IQKeyboardManagerSwift
import IQKeyboardToolbarManager
import UserNotifications
import GoogleMaps
import GooglePlaces
import FBSDKCoreKit
import Firebase
import GoogleSignIn

var videoURLs1 : [URL] = []
var receivedVideoURLs1 : [URL] = []
var videoArr1: [URL] = []

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    var imgArr1: [UIImage] = []
    var btnImageView1 : UIImage?
    var recordedVideos1 : [URL] = []
    var window: UIWindow?


    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        print("Document Directory : ",FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).last ?? "Not Found")
        print("Application Open")
        ApplicationDelegate.shared.application(
                application,
                didFinishLaunchingWithOptions: launchOptions
            )

        addIQKeyboardManagerVariables()
        //AIzaSyCpLJbuUUF_cM7UIcSTIJy7-TA3zRAvC3I

        
        GMSPlacesClient.provideAPIKey("AIzaSyDbArELia4n5rp8Jqq1NanUrzyEAA0BIPw") // AIzaSyCKsLPlGdnoV_pGe3BrrTqd3oxqlhKBUJc
        GMSServices.provideAPIKey("AIzaSyDbArELia4n5rp8Jqq1NanUrzyEAA0BIPw")

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if granted {
                print("Notification permission granted.")
            } else {
                print("Notification permission denied.")
            }
        }
        
        
       
        FirebaseApp.configure()
        
        let googleClientID = "651648912729-vvoe53gr0vhfo0nqk9cruejinm5p7snr.apps.googleusercontent.com"
        let configuration = GIDConfiguration(clientID: googleClientID)
        GIDSignIn.sharedInstance.configuration = configuration
        
        return true
    }
    
    func addIQKeyboardManagerVariables() {
        IQKeyboardManager.shared.isEnabled = true
        IQKeyboardManager.shared.resignOnTouchOutside = true
        IQKeyboardToolbarManager.shared.isEnabled = true
    }
    
    func application(
        _ app: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey : Any] = [:]
    ) -> Bool {
        var flag : Bool = false
         if ApplicationDelegate.shared.application(
            app,
            open: url,
            sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String,
            annotation: options[UIApplication.OpenURLOptionsKey.annotation]
         ){
             flag = ApplicationDelegate.shared.application(
                app,
                open: url,
                sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String,
                annotation: options[UIApplication.OpenURLOptionsKey.annotation]
             )
         }
        else{
            flag = GIDSignIn.sharedInstance.handle(url)
        }
        return flag
    }

    
    func applicationDidBecomeActive(_ application: UIApplication) {
        print("Application move in active state")
    }
    
    func applicationWillResignActive(_ application: UIApplication) {
        print("Application move in Inactive state")
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        print("Application move in background")
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        print("Application move in foreground State")
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        print("Application will terminate")
    }
    
    
   

    // MARK: - Core Data stack

    lazy var persistentContainer: NSPersistentContainer = {
        /*
         The persistent container for the application. This implementation
         creates and returns a container, having loaded the store for the
         application to it. This property is optional since there are legitimate
         error conditions that could cause the creation of the store to fail.
        */
        let container = NSPersistentContainer(name: "Vivek_demo")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                 
                /*
                 Typical reasons for an error here include:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Check the error message to determine what the actual problem was.
                 */
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()

    // MARK: - Core Data Saving support

    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }

}

