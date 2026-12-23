import Foundation
import UIKit
import CoreMotion
import SwiftUI
import MapKit
class MotionSensorNaked: NSObject, ObservableObject
{
    let location = LocationManager()
    @Published var elapsedTime: Double = 0.0
    private var timer = Timer()
    @Published var isStarted = false
    @Published var xStr = "0.0"
    @Published var yStr = "0.0"
    @Published var zStr = "0.0"
    @Published var xMag = "0.0"
    @Published var yMag = "0.0"
    @Published var zMag = "0.0"
    @Published var sAve=0.0
    @Published var mAve=0.0
    @Published var sVar=0.0
    @Published var mVar=0.0
    @Published var xs = 0.0
    @Published var ys = 0.0
    @Published var zs = 0.0
    @Published var xm = 0.0
    @Published var ym = 0.0
    @Published var zm = 0.0
    @Published var exs=0.0
    @Published var exm=0.0
    var csv = ""
    @Published var Running = false
    @Published var Run = "0"
    @Published var RunningValue = "0"
    var STR: [Double] = []
    var MAG: [Double] = []
    var SMED: [Double] = []
    var MMED: [Double] = []
    var Time = "0.0"
    @AppStorage("Line_key") var LineStorage = ""
    @Published var theText: String = ""
    @Published var NotifText: String = "測定中です"
     var Memo = false
    let motionManager = CMMotionManager()
    var Notified = true
    func run()
    {
        if Run == "0"
        {
            Run = "1"
        }
        else
        {
            Run = "0"
        }
    }
    func MainMove()
    {
        if Memo
        {
            csv = ""
            csv += "Time" + "," + "sAve" + "," + "mAve" + "," + "StationDistance" + "," + "preStationDistance" + "," + "nextStationDistance" + "," + "Running" + "," + "RealRun" + "\r\n"
        }
        self.Notified=true
        self.elapsedTime = 0.0
        if motionManager.isAccelerometerAvailable
        {
            motionManager.accelerometerUpdateInterval = 0.1
            motionManager.startAccelerometerUpdates(to: OperationQueue.current!) {(motion:CMAccelerometerData?, error:Error?) in self.updateMotionData(motionData: motion!)}
        }
        if motionManager.isMagnetometerAvailable
        {
            motionManager.magnetometerUpdateInterval = 0.1
            motionManager.startMagnetometerUpdates(to: OperationQueue.current!) {(motion:CMMagnetometerData?,error:Error?) in self.updateMagnetData(magnetData: motion!)}
        }
        guard !timer.isValid else {return}
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true)
        { [self] _ in
            self.elapsedTime += 0.1
            self.elapsedTime = round(self.elapsedTime*10)/10
            self.xs = Double(self.xStr)!
            self.ys = Double(self.yStr)!
            self.zs = Double(self.zStr)!
            self.xm = Double(self.xMag)!
            self.ym = Double(self.yMag)!
            self.zm = Double(self.zMag)!
            self.xs *= self.xs
            self.ys *= self.ys
            self.zs *= self.zs
            self.xm *= self.xm
            self.ym *= self.ym
            self.zm *= self.zm
            self.exs = sqrt(self.xs+self.ys+self.zs)
            self.Time = String(self.elapsedTime)
            self.exm = sqrt(self.xm+self.ym+self.zm)
            self.STR.append(self.exs)
            self.MAG.append(self.exm)
            if self.elapsedTime >= 2.0&&self.elapsedTime.truncatingRemainder(dividingBy: 2.0) == 0.0
            {
                self.sVar=self.variance(self.STR)
                self.mVar=self.variance(self.MAG)
                self.SMED.append(self.sVar)
                self.MMED.append(self.mVar)
                self.STR.removeAll()
                self.MAG.removeAll()
                if Memo
                {
                    self.csv += self.Time + "," + String(self.sAve) + "," + String(self.mAve) + "," + String(self.location.StationDistance) + "," + String(self.location.preStationDistance) + "," + String(self.location.nextStationDistance) + "," + self.RunningValue + "," + self.Run + "\r\n"
                }
            }
            if self.SMED.count >= 3
            {
                self.SMED[1]=self.median(self.SMED)
                self.sAve=self.average(self.SMED)*100000
                self.SMED.remove(at: 0)
            }
            if self.MMED.count >= 3
            {
                self.MMED[1]=self.median(self.MMED)
                self.mAve=self.average(self.MMED)
                self.MMED.remove(at: 0)
            }
            if self.sAve>5&&self.mAve>5
            {
                self.Running = true
                self.RunningValue = "1"
            }
            else
            {
                if self.Running
                {
                    self.location.requestLocation()
                    if let location = self.location.Location
                    {
                        self.location.createMap()
                        self.location.StationDistance = self.location.distance(lat1: location.latitude, lng1: location.longitude, lat2: self.location.LatStorage, lng2: self.location.LongStorage)
                        self.location.preStationDistance = self.location.distance(lat1: location.latitude, lng1: location.longitude, lat2: self.location.preLatStorage, lng2: self.location.preLongStorage)
                        self.location.nextStationDistance = self.location.distance(lat1: location.latitude, lng1: location.longitude, lat2: self.location.nextLatStorage, lng2: self.location.nextLongStorage)
                    }
                    if self.location.StationDistance <= 1000.0 && self.location.StationDistance > 0.0
                    {
                        if(self.Notified)
                        {
                            self.NotifText = "まもなく"+self.theText+"駅に到着します"
                            sendNotificationRequest(title: self.theText,time: 1)
                            self.Notified=false
                        }
                    }
                    else if self.location.preStationDistance <= 500.0 && self.location.preStationDistance > 0.0 || self.location.nextStationDistance <= 500.0 && self.location.nextStationDistance > 0.0
                    {
                        if(self.Notified)
                        {
                            self.NotifText = "１駅後に"+self.theText+"駅に到着します"
                            sendNotificationRequest(title: self.theText, time: 30)
                            self.Notified=false
                        }
                    }
                    else
                    {
                        self.NotifText = "測定中です"
                    }
                    self.RunningValue = "0"
                }
                self.Running = false
            }
        }
        isStarted = true
    }
    func start()
    {
        MainMove()
    }
    func memostart()
    {
        self.Memo = true
        MainMove()
    }
    func sum(_ array:[Double])->Double
    {
        return array.reduce(0,+)
    }
    func average(_ array:[Double])->Double
    {
        return self.sum(array) / Double(array.count)
    }
    func variance(_ array:[Double])->Double
    {
        let left=self.average(array.map{pow($0, 2.0)})
        let right=pow(self.average(array), 2.0)
        let count=array.count
        return (left-right)*Double(count/(count-1))
    }
    func median(_ array:[Double])->Double
    {
        let count=array.count-1
        if count%2==0
        {
            return array[Int(count/2)]
        }
        else
        {
            return((array[Int(floor(Double(count/2)))]+array[Int(floor(Double(count/2)))+1]) / 2)
        }
    }
    func stopmove()
    {
        timer.invalidate()
        if Memo
        {
            var dateFormat: DateFormatter
            {
                let df = DateFormatter()
                df.dateFormat = "YYYYMMddHHmm"
                return df
            }
            let theDate = Date()
            let tmpFile: URL = URL(fileURLWithPath: "motion_" + dateFormat.string(from: theDate) + ".csv", relativeTo: FileManager.default.temporaryDirectory)
            if let strm = OutputStream(url: tmpFile, append: false)
            {
                strm.open()
                let BOM = "\u{feff}"
                strm.write(BOM, maxLength: 3)
                let data = csv.data(using: .utf8)
                _ = data?.withUnsafeBytes
                {
                    strm.write($0.baseAddress!, maxLength: Int(data?.count ?? 0))
                }
                strm.close()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.001)
            {
                shareApp(shareText: self.csv, shareLink: tmpFile.absoluteURL)
            }
            self.Memo = false
        }
        isStarted = false
        motionManager.stopAccelerometerUpdates()
        motionManager.stopMagnetometerUpdates()
    }
    private func updateMotionData(motionData:CMAccelerometerData)
    {
        xStr = String(motionData.acceleration.x)
        yStr = String(motionData.acceleration.y)
        zStr = String(motionData.acceleration.z)
    }
    private func updateMagnetData(magnetData:CMMagnetometerData)
    {
        xMag = String(magnetData.magneticField.x)
        yMag = String(magnetData.magneticField.y)
        zMag = String(magnetData.magneticField.z)
    }
}
private func shareApp(shareText: String, shareLink: URL ) {
    let items = [shareLink] as [Any]
    let activityVC = UIActivityViewController(activityItems: items, applicationActivities: nil)
    if UIDevice.current.userInterfaceIdiom == .pad {
        let deviceSize = UIScreen.main.bounds
        if let popPC = activityVC.popoverPresentationController {
            popPC.sourceView = activityVC.view
            popPC.barButtonItem = .none
            popPC.sourceRect = CGRect(x:deviceSize.size.width/2, y: deviceSize.size.height, width: 0, height: 0)
        }
    }
    let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene
    let rootVC = windowScene?.windows.first?.rootViewController
    rootVC?.present(activityVC, animated: true,completion: {})
}
