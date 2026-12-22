import SwiftUI
import UserNotifications
import CoreLocation
import Foundation
import MapKit
class AppDelegate:NSObject,UIApplicationDelegate,UNUserNotificationCenterDelegate
{
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        let center = UNUserNotificationCenter.current()
        let locationManager = CLLocationManager()
        center.requestAuthorization(options: [.alert, .sound]) { granted, error in
            if granted
            {
                locationManager.requestWhenInUseAuthorization()
                print("AppDelegate:通知を許可されました！")
                center.delegate = self
            }
            else
            {
                locationManager.requestWhenInUseAuthorization()
                print("AppDelegate:通知を拒否されました...")
            }
        }
        return true
    }
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
            if #available(iOS 14.0, *)
            {
                completionHandler([[.banner, .list, .sound]])
            } else
            {
                completionHandler([[.alert, .sound]])
            }
        }
}

struct ContentView: View
{
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    let viewKinds:[Int] = [0,1,2]
    @AppStorage("View_key") var SelectView = 0
    @AppStorage("Text_key") var TextStorage = ""
    @AppStorage("Line_key") var LineStorage = ""
    @State var listText = ""
    @State var theText = UserDefaults.standard.string(forKey: "Text_key") ?? ""
    @ObservedObject var sensor = MotionSensorNaked()
    @ObservedObject var location = LocationManager()
    @State var isRunning = false
    @State var locationRegion = MKCoordinateRegion()
    
    var body: some View
    {
        VStack
        {
            switch SelectView
            {
            case 0:
                NavigationView
                {
                    List(0 ..< self.location.stationList.count, id:\.self){item in
                        Button(listText+"駅"+"("+self.location.stationList[item]+")")
                        {
                            TextStorage = listText
                            self.sensor.theText = listText
                            LineStorage = self.location.stationList[item]
                            self.location.pointTest(stationName: listText, lineName: self.location.stationList[item])
                            self.sensor.start()
                            SelectView = 1
                            self.sensor.NotifText = "測定中です"
                            self.sensor.location.StationDistance = 0.0
                            self.sensor.location.preStationDistance = 0.0
                            self.sensor.location.nextStationDistance = 0.0
                        }
                    }
                    .navigationTitle(Text(""))
                    .searchable(text: $theText, prompt: "駅名の検索")
                }
                .onSubmit(of: .search)
                {
                    
                    self.location.stationList.removeAll()
                    if let i = theText.firstIndex(of: "駅")
                    {
                        theText.remove(at: i)
                    }
                    self.location.moveTest(stationName: theText)
                    listText = theText
                }
            case 1:
                NavigationView
                {
                     VStack
                    {
//                        Map(coordinateRegion: self.sensor.location.Region)
                        Text(self.sensor.NotifText)
                        Text(TextStorage+"駅まで"+"\(self.sensor.location.StationDistance)m")
                        if self.location.preStation != ""
                        {
                            Text(self.location.preStationStorage+"駅まで\(self.sensor.location.preStationDistance)m")
                        }
                        if self.location.nextStation != ""
                        {
                            Text(self.location.nextStationStorage+"駅まで\(self.sensor.location.nextStationDistance)m")
                        }
                        Text("走行"+self.sensor.RunningValue)
                        Text("加速度\(self.sensor.sAve)")
                        Text("磁気\(self.sensor.mAve)")
                    }
                    .navigationTitle(Text(""))
                    .navigationBarItems(
                        leading: Button("\(Image(systemName: "circle.fill"))")
                        {
                            self.sensor.stopmove()
                            self.sensor.memostart()
                            SelectView = 2
                        },
                        trailing: Button("\(Image(systemName: "gearshape"))")
                        {
                            self.sensor.stopmove()
                            SelectView = 0
                        }
                    )
                }
            case 2:
                NavigationView{
                    VStack{
                        Text(self.sensor.NotifText)
                        Text(TextStorage+"駅まで"+"\(self.sensor.location.StationDistance)m")
                        if self.location.preStation != ""
                        {
                            Text(self.location.preStationStorage+"駅まで\(self.sensor.location.preStationDistance)m")
                        }
                        if self.location.nextStation != ""
                        {
                            Text(self.location.nextStationStorage+"駅まで\(self.sensor.location.nextStationDistance)m")
                        }
                        Text("走行"+self.sensor.RunningValue)
                        Text("加速度\(self.sensor.sAve)")
                        Text("磁気\(self.sensor.mAve)")
                        Toggle(isOn: $isRunning)
                        {
                            Text("走行中")
                                .font(.largeTitle)
                        }
                        .fixedSize()
                        .padding(50)
                        .onChange(of: isRunning)
                        { newwValue in
                            self.sensor.run()
                        }
                        .padding(50)
                    }
                    .navigationTitle(Text(""))
                    .navigationBarItems(
                        leading: Button("\(Image(systemName: "square.fill"))"){
                            self.sensor.stopmove()
                            self.sensor.start()
                            SelectView = 1
                        }
                    )
                }
            default:
                Text("default")
                //Map(coordinateRegion: sensor.location.Region)
            }
            Text("※このアプリはHeartrails Express APIを使っています。")
                .font(.footnote)
        }
    }
}
struct ContentView_Previews: PreviewProvider {
    let locationManager = CLLocationManager()
    static var previews: some View {
        ContentView()
    }
}
func sendNotificationRequest(title: String,time: Int){
    let content = UNMutableNotificationContent()
    content.title = "メトロアラーム"
    content.body = "まもなく"+title+"駅に到着します。"
    content.sound = UNNotificationSound.default
    let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(time), repeats: false)
    let request = UNNotificationRequest(identifier: "通知No.1", content: content, trigger: trigger)
    UNUserNotificationCenter.current().add(request)
    print("sendNotificationRequest: 通知を送りました")
}
