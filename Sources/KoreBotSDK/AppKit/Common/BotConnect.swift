//
//  BotConnect.swift
//  KoreBotSDKFrameWork
//
//  Created by Kartheek.Pagidimarri on 17/05/21.
//  Copyright © 2021 Kartheek.Pagidimarri. All rights reserved.
//

import UIKit
import Alamofire

import CoreData

open class BotConnect: NSObject {
    let bundle = Bundle.sdkModule
    public var showQuickRepliesBottom = true
    public var showVideoOption = true
    public var closeAgentChatEventName = "close_agent_chat"
    public var closeButtonEventName = "close_button_event"
    public var minimizeButtonEventName = "minimize_button_event"
    public var isZenDeskEvent = false
    public var history_enable = true
    public var history_batch_size = 20
    public var koreSDkLanguage = "en"
    public var networkOnResumeCallingHistory = true
    public var setIsShowBotIconTop = false
    public var device_Token: String? = nil
    public var botViewController:ChatMessagesViewController!
    public var composeBar_Placeholder = ""
    public var tap_To_Speak = ""
    public var close_Or_MinimizeTitle = "" //Title of the popup displayed when the back button is tapped.
    public var close_Btn = "" // Title of the Close button in the popup
    public var minimize_Btn = "" // Title of the Minimise button in the popup
    public var cancel_Btn = "" // Title of the Cancel button in the popup
    public var alert_Ok = ""
    public var leftMenu_Title = ""
    public var confirm_Title = ""
    public var please_Try_Again = ""
    public var sessionExpiry_Msg = ""
    public var videoDownload_AlertTitle = ""
    public var fileDownloading_ToastMsg = ""
    public var fileSavedSuccessfully_ToastMsg = ""
    public var videoDownload_AlertCancelTitle = ""
    public var vileDownloadFailed_ToastMsg = ""
    public var closeOrMinimizeEvent: ((_ dic: [String:Any]?) -> Void)!
    public var locaNotificationEvent: ((_ dic: [String:Any]?) -> Void)!
    public var buttonsCornerRadious = 5.0
    public var buttonsTextBoraderColor: UIColor? = nil
    public var isShowMinimiseButton = false
    public var isShowBackButton = true
    public var isShowTokenExpiryAlertView = false
    /// Shows "Answered by AI" below incoming text messages.
    public var isShowAnswerdByAi = false
    public var answerdByAiTitle = ""
    public var setBubbleDateFormat = "EE, MMM dd yyyy 'at' hh:mm:ss a"  //set bubbleview dateformat
    public var reConnectionBySDK = true //Set the variable to enable or disable reconnection inside the sdk
    public var sendAllDeepLink: Bool = false //All clickable text and WebView URLs should navigate through the host app.
    public var agentImage: UIImage? = nil
    public var agentImageUrlString: String? = nil
    public var default_Notifications = true
    public var sendFailedMsgTitle = "" // Message displayed when sending fails; empty uses Localizable
    public var resendMsgBtnTitle = "" // Resend button title; empty uses Localizable
    public var orTitle = "" // Separator between resend and delete; empty uses Localizable
    public var deleteMsgTitle = "" // Delete button title; empty uses Localizable
    public var enableButtonClicksOnAnyPosition = false
    public var disabledNumbersHyperlink = false
    public var isShowMinimizeInCloseAlertDialog = true
    // MARK: - init
    public override init() {
        super.init()
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    public func show(){
        customSettings()
        
        guard let rootViewController = UIApplication.shared.keyWindow?.rootViewController else {
            return
        }
        
        botViewController = ChatMessagesViewController()
        isChatMessageViewControllerPresent = true
        let navigationController = UINavigationController(rootViewController: botViewController)
        navigationController.isNavigationBarHidden = true
        navigationController.modalPresentationStyle = .fullScreen
        botViewController.title = SDKConfiguration.botConfig.chatBotName
        botViewController.modalPresentationStyle = .fullScreen
        rootViewController.present(navigationController, animated: false)
        
         botViewController.closeAndMinimizeEvent = { [weak self] (Dic) in
            if let dic = Dic {
                if self?.closeOrMinimizeEvent != nil{
                    self?.closeOrMinimizeEvent(dic)
                }
            }
        }
        
        botViewController.locaNotificationEvent = { [weak self] (Dic) in
           if let dic = Dic {
               if self?.locaNotificationEvent != nil{
                   self?.locaNotificationEvent(dic)
               }
           }
       }
    }
    
    public func show(in viewController: UIViewController){
        customSettings()
        botViewController = ChatMessagesViewController()
        isChatMessageViewControllerPresent = false
        botViewController.isShowHeaderView = true
        let navigationController = UINavigationController(rootViewController: botViewController)
        navigationController.isNavigationBarHidden = true
        botViewController.title = SDKConfiguration.botConfig.chatBotName
        botViewController.edgesForExtendedLayout =  []
        viewController.navigationController?.show(botViewController, sender: nil)
        
        botViewController.closeAndMinimizeEvent = { [weak self] (Dic) in
           if let dic = Dic {
               if self?.closeOrMinimizeEvent != nil{
                   self?.closeOrMinimizeEvent(dic)
               }
           }
       }
       
       botViewController.locaNotificationEvent = { [weak self] (Dic) in
          if let dic = Dic {
              if self?.locaNotificationEvent != nil{
                  self?.locaNotificationEvent(dic)
              }
          }
      }
    }
    
    func customSettings(){
        isShowAnswerdByAiGlobal = isShowAnswerdByAi
        isShowQuickRepliesBottom = showQuickRepliesBottom
        isShowVideoOption = showVideoOption
        close_AgentChat_EventName = closeAgentChatEventName
        close_Button_EventName = closeButtonEventName
        minimize_Button_EventName = minimizeButtonEventName
        isZenDesk_Event = isZenDeskEvent
        SDKConfiguration.botConfig.isShowChatHistory = history_enable
        SDKConfiguration.botConfig.history_batch_size = history_batch_size
        isShowMiniMizeButton = isShowMinimiseButton
        isShowBackBtn = isShowBackButton
        laguageSettings()
        SDKConfiguration.botConfig.deviceToken = device_Token
        loadCustomFonts()
        isCallingHistoryApi = true
        isNetworkOnResumeCallingHistory = networkOnResumeCallingHistory
        isShowBotIconTop = setIsShowBotIconTop
        buttonTemplteBtnsCornerRadious = buttonsCornerRadious
        buttonTemplteBtnsTextBoraderColor = buttonsTextBoraderColor
        isShowTokenExpiryAlertV = isShowTokenExpiryAlertView
        agent_Image = agentImage
        agent_Image_UrlString = agentImageUrlString
        default_notifications = default_Notifications
        if setBubbleDateFormat.contains("y") ||
            setBubbleDateFormat.contains("M") ||
            setBubbleDateFormat.contains("d") {
            bubbleView_DateFormat = setBubbleDateFormat
        } else {
            bubbleView_DateFormat = "EE, MMM dd yyyy 'at' hh:mm:ss a"
        }
        isReconnectionBySdk = reConnectionBySDK
        isSame_PageNavigation = sendAllDeepLink
        disabledNumbersHyper_link = disabledNumbersHyperlink
        buttons_Remain_Clickable = enableButtonClicksOnAnyPosition
        isShowMinimize_InCloseAlertDialog = isShowMinimizeInCloseAlertDialog
        if !isIntialiseFileUpload{
            isIntialiseFileUpload = true
            filesUpload()
        }
    }
    
    public func setBrandingConfig(configTheme:ActiveTheme){
        localActiveTheme = configTheme
    }
    
    public func setStatusBarBackgroundColor(bgColor: UIColor){
        statusBarBackgroundColor = bgColor
    }
    
    public func setBottomStatusBarBackgroundColor(bgColor: UIColor){
        statusBarBottomBackgroundColor = bgColor
    }
    
    public func setConnectionMode(connectMode: String){
        connectModeString = "&ConnectionMode="+connectMode
    }
    
    public func socketDisconnect(){
        isShowWelcomeMsg = true
        if botViewController != nil{
            botViewController.socketDisconnect()
        }
    }
    
    public func socketConnect(isReconnect:Bool){
        if botViewController != nil{
            botViewController.socketConnect(isReconnect: isReconnect)
        }
    }
    
    public func subscribeNotifications(){
        if botViewController != nil{
            botViewController.subscribeNotifications()
        }
    }
    
    public func unsubscribeNotifications(){
        if botViewController != nil{
            botViewController.unsubscribeNotifications()
        }
    }
    
    /// Current socket connection state. Returns `.NONE` if the chat UI is not open.
    public func socketConnectionState() -> BotClientConnectionState {
        return botViewController?.socketConnectionState() ?? .NONE
    }
    
    /// Human-readable socket state (e.g. `"Connected"`, `"No Network"`).
    public func socketConnectionStateDescription() -> String {
        return botViewController?.socketConnectionStateDescription() ?? "None"
    }
    
    // MARK: - Downloads saved by SDK 6.0.3 and older
    /// Files that SDK 6.0.3 and older saved in the app's Documents folder when
    /// the user downloaded a file (PDF and other file templates) or a video from
    /// the chat. Those files are included in device backups.
    ///
    /// The SDK finds them by their names, which hold the time the download started,
    /// and by their creation dates. Check the result against the app's own file
    /// names before deleting. Audio downloads were named only from their URLs and
    /// can't be told apart from other files, so they are never returned.
    public func legacyChatDownloads() -> [URL] {
        return LegacyChatDownloads.find()
    }
    
    /// Deletes the files `legacyChatDownloads()` returns, except those for which
    /// `shouldRemove` returns `false`, and returns the files deleted.
    /// The SDK never calls this itself; call it, for example, once when the app starts.
    @discardableResult
    public func removeLegacyChatDownloads(where shouldRemove: (URL) -> Bool = { _ in true }) -> [URL] {
        return LegacyChatDownloads.remove(where: shouldRemove)
    }
    
    public func setCustom_JwToken(customJWToken: String, customData:[String: Any], queryParameters:[[String: Any]]){
        SDKConfiguration.botConfig.customJWToken = customJWToken
        SDKConfiguration.botConfig.customData = customData as [String: Any]
        SDKConfiguration.botConfig.queryParameters = queryParameters as [[String: Any]]
    }
    // MARK: MinimiseChatBot
    public func minimizeChatBot(){
        guard botViewController != nil else { return }
        botViewController.minimizeChatBotWindow()
    }
    // MARK: CloseChatBot
    public func closeChatBot(){
        guard botViewController != nil else { return }
        botViewController.closeChatWindow()
    }
    func loadCustomFonts(){
        regularCustomFont = "HelveticaNeue"
        mediumCustomFont = "HelveticaNeue-Medium"
        boldCustomFont = "HelveticaNeue-Bold"
        semiBoldCustomFont = "HelveticaNeue-Semibold"
        italicCustomFont =  "HelveticaNeue-Italic"
    }
    
    func filesUpload(){
        let koraApplication = KoraApplication.sharedInstance
        if !koraApplication.isStackInitialised() {
            
        }
        
        if koraApplication.account == nil {
            
        }
        
        KoraApplication.sharedInstance.prepareNewAccount(userInfo: [:], auth: [:]) { (success, error) in
            
        }
    }
    
    public func initialize(_ clientId: String, clientSecret: String, botId: String, chatBotName: String, identity: String, isAnonymous: Bool, isWebhookEnabled: Bool, JWTServerUrl: String, BOTServerUrl: String, BrandingUrl: String, customData: [String: Any], queryParameters:[[String: Any]], customJWToken: String){
        
        customSettings()
        
        SDKConfiguration.botConfig.clientId = clientId as String
        SDKConfiguration.botConfig.clientSecret = clientSecret as String
        SDKConfiguration.botConfig.botId = botId as String
        SDKConfiguration.botConfig.chatBotName = chatBotName as String
        SDKConfiguration.botConfig.identity = identity as String
        SDKConfiguration.botConfig.isAnonymous =  isAnonymous as Bool
        SDKConfiguration.botConfig.isWebhookEnabled =  isWebhookEnabled as Bool
        SDKConfiguration.serverConfig.JWT_SERVER = JWTServerUrl as String
        SDKConfiguration.serverConfig.BOT_SERVER = BOTServerUrl as String
        SDKConfiguration.serverConfig.Branding_SERVER = BrandingUrl as String
        SDKConfiguration.botConfig.customData = customData as [String: Any]
        SDKConfiguration.botConfig.queryParameters = queryParameters as [[String: Any]]
        SDKConfiguration.botConfig.customJWToken = customJWToken
    }
    
    public func showOrHideFooterViewIcons(isShowSpeachToTextIcon:Bool, isShowAttachmentIcon:Bool, isShowMenuBtnIcon: Bool? = nil){
        SDKConfiguration.botConfig.isShowSpeachToTextIcon = isShowSpeachToTextIcon
        SDKConfiguration.botConfig.isShowAttachmentIcon = isShowAttachmentIcon
        if let showMenu = isShowMenuBtnIcon{
            isShowComposeMenuBtn = showMenu
        }
    }
    
    func laguageSettings(){
        //let locale = NSLocale.current.languageCode
        var localizedText = koreSDkLanguage
            if let path = bundle.path(forResource: localizedText, ofType: "lproj") {
                  let bundle = Bundle(path: path)
                  getLaguageValues(bundle: bundle!)
            }else{
                if let url = bundle.url(forResource: localizedText, withExtension: "lproj", subdirectory: "Languages"){
                    let bundle = Bundle(url: url)
                    getLaguageValues(bundle: bundle!)
                }else{
                    //localizedText = Text("How to change the language inside of the app.", bundle: bundleImage)
                }
            }
    }
    
    func getLaguageValues(bundle: Bundle){
        if composeBar_Placeholder != ""{
            composeBarPlaceholder = composeBar_Placeholder
        }else{
            composeBarPlaceholder = bundle.localizedString(forKey: "composeBarPlaceholder", value: "", table: nil)
        }
        
        if tap_To_Speak != ""{
            tapToSpeak = tap_To_Speak
        }else{
            tapToSpeak = bundle.localizedString(forKey: "tapToSpeak", value: "", table: nil)
        }
        
        if answerdByAiTitle != ""{
            answeredByAI = answerdByAiTitle
        }else{
            answeredByAI = bundle.localizedString(forKey: "answeredByAI", value: answeredByAI, table: nil)
        }
        
        if close_Or_MinimizeTitle != ""{
            closeOrMinimizeMsg = close_Or_MinimizeTitle
        }else{
            closeOrMinimizeMsg = bundle.localizedString(forKey: "closeOrMinimizeMsg", value: "", table: nil)
        }
        
        if close_Btn != ""{
            closeMsg = close_Btn
        }else{
            closeMsg = bundle.localizedString(forKey: "closeMsg", value: "", table: nil)
        }
        
        if minimize_Btn != ""{
            minimizeMsg = minimize_Btn
        }else{
            minimizeMsg = bundle.localizedString(forKey: "minimizeMsg", value: "", table: nil)
        }
        
        if cancel_Btn != ""{
            cancelMsg = cancel_Btn
        }else{
            cancelMsg = bundle.localizedString(forKey: "cancelMsg", value: "", table: nil)
        }
        
        if alert_Ok != ""{
            alertOk = alert_Ok
        }else{
            alertOk = bundle.localizedString(forKey: "alertOk", value: "", table: nil)
        }
        
        if leftMenu_Title != ""{
            leftMenuTitle = leftMenu_Title
        }else{
            leftMenuTitle = bundle.localizedString(forKey: "leftMenuTitle", value: "", table: nil)
        }
        
        if confirm_Title != ""{
            confirm = confirm_Title
        }else{
            confirm = bundle.localizedString(forKey: "confirm", value: "", table: nil)
        }
        
        if please_Try_Again != ""{
            pleaseTryAgain = please_Try_Again
        }else{
            pleaseTryAgain = bundle.localizedString(forKey: "pleaseTryAgain", value: "", table: nil)
        }
        
        if sessionExpiry_Msg != ""{
            sessionExpiryMsg = sessionExpiry_Msg
        }else{
            sessionExpiryMsg = bundle.localizedString(forKey: "sessionExpiryMsg", value: "", table: nil)
        }
        
        if videoDownload_AlertTitle != ""{
            videoDownloadAlertTitle = videoDownload_AlertTitle
        }else{
            videoDownloadAlertTitle = bundle.localizedString(forKey: "videoDownloadAlertTitle", value: videoDownloadAlertTitle, table: nil)
        }
        
        if fileDownloading_ToastMsg != ""{
            fileDownloadingToastMsg = fileDownloading_ToastMsg
        }else{
            fileDownloadingToastMsg = bundle.localizedString(forKey: "fileDownloadingToastMsg", value: fileDownloadingToastMsg, table: nil)
        }
        
        if fileSavedSuccessfully_ToastMsg != ""{
            fileSavedSuccessfullyToastMsg = fileSavedSuccessfully_ToastMsg
        }else{
            fileSavedSuccessfullyToastMsg = bundle.localizedString(forKey: "fileSavedSuccessfullyToastMsg", value: fileSavedSuccessfullyToastMsg, table: nil)
        }
        
        if videoDownload_AlertCancelTitle != ""{
            videoDownloadAlertCancelTitle = videoDownload_AlertCancelTitle
        }else{
            videoDownloadAlertCancelTitle = bundle.localizedString(forKey: "videoDownloadAlertCancelTitle", value: videoDownloadAlertCancelTitle, table: nil)
        }
        if vileDownloadFailed_ToastMsg != ""{
            vileDownloadFailedToastMsg = vileDownloadFailed_ToastMsg
        }else{
            vileDownloadFailedToastMsg = bundle.localizedString(forKey: "fileDownloadFailedToastMsg", value: vileDownloadFailedToastMsg, table: nil)
        }
        
        copiedMsg = bundle.localizedString(forKey: "copiedMsg", value: copiedMsg, table: nil)
        
        if sendFailedMsgTitle != "" {
            sendFailedMsg_Title = sendFailedMsgTitle
        } else {
            sendFailedMsg_Title = bundle.localizedString(forKey: "sendFailedMsgTitle", value: "Sending failed.", table: nil)
        }
        
        if resendMsgBtnTitle != "" {
            resendMsgBtn_Title = resendMsgBtnTitle
        } else {
            resendMsgBtn_Title = bundle.localizedString(forKey: "resendMsgBtnTitle", value: "Resend", table: nil)
        }
        
        if orTitle != "" {
            or_Title = orTitle
        } else {
            or_Title = bundle.localizedString(forKey: "orTitle", value: "or", table: nil)
        }
        
        if deleteMsgTitle != "" {
            deleteMsg_Title = deleteMsgTitle
        } else {
            deleteMsg_Title = bundle.localizedString(forKey: "deleteMsgTitle", value: "Delete", table: nil)
        }
    }
    
    @available(*, deprecated, message: "Please use addCustomTemplates(numbersOfViews:[BubbleView], customerTemplaateTypes:[String])")
    public func customTemplatesFromCustomer(numbersOfViews:[BubbleView.Type], customerTemplaateTypes:[String]){
        arrayOfViews = numbersOfViews
        arrayOfTemplateTypes = customerTemplaateTypes
        print(arrayOfViews.count)
    }
    
    public func addCustomTemplates(numbersOfViews:[BubbleView.Type], customerTemplaateTypes:[String]){
        arrayOfViews = numbersOfViews
        arrayOfTemplateTypes = customerTemplaateTypes
        print(arrayOfViews.count)
    }
    
    public func addCustomHeaderView(headerView: KoreCustomHeaderView, headerViewHeight: Double? = 64.0){
        customHeaderView = headerView
        customHeaderViewHeight = headerViewHeight ?? 64.0
    }
    public func addCustomFooterComposeBarView(footerView: ComposeBarView, growingTxtV: KREGrowingTextView){
        dynamicFooterview = footerView
        dynamicGrowingTxtv = growingTxtV
    }
    
    public func addCustomFooterAudioComposeBar(footerView: AudioComposeView){
        dynamicAudioComposeFooterview = footerView
    }
}
