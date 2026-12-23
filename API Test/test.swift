import CoreLocation
import MapKit
import Foundation
import SwiftUI
class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate{
    @AppStorage("Lat_key") var LatStorage = 0.0
    @AppStorage("Long_key") var LongStorage = 0.0
    @AppStorage("preLat_key") var preLatStorage = 0.0
    @AppStorage("preLong_key") var preLongStorage = 0.0
    @AppStorage("nextLat_key") var nextLatStorage = 0.0
    @AppStorage("nextLong_key") var nextLongStorage = 0.0
    @AppStorage("nextStation_key") var nextStationStorage = ""
    @AppStorage("preStation_key") var preStationStorage = ""
    @Published var locationLatitude = 0.0
    @Published var locationLongitude = 0.0
    @Published var locationManager = CLLocationManager()
    @Published var Location: CLLocationCoordinate2D?
    @Published var Region:MKCoordinateRegion = MKCoordinateRegion()
    override init() {
        super.init()
        locationManager.delegate = self;
    }
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        request()
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Location = locations.last?.coordinate
    }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print(error.localizedDescription)
        
        request()
    }
    func requestLocation() {
        request()
    }
    func createMap(){
        //マップの表示の設定を行う
        //経度と緯度の値を含む座標構造
        let coordinate = CLLocationCoordinate2DMake(Location?.latitude ?? 0.0, Location?.longitude ?? 0.0)
        //設定
        self.Region = MKCoordinateRegion(center: coordinate,latitudinalMeters: 300,longitudinalMeters: 300)
        //マップに反映させる
    }
    private func request() {
                if (locationManager.authorizationStatus == .authorizedWhenInUse) {
            locationManager.requestLocation()
        }
    }
    //駅の名前一覧
    @Published var Station = ""
    @Published var stationList: [String] = []
    //目的地の駅の情報
    @Published var stationLatitude = 0.0
    @Published var stationLongitude = 0.0
    @Published var preStation = ""
    @Published var nextStation = ""
    //前の駅の情報
    @Published var preStationLatitude = 0.0
    @Published var preStationLongitude = 0.0
    //次の駅の情報
    @Published var nextStationLatitude = 0.0
    @Published var nextStationLongitude = 0.0
    //距離の情報
    @Published var StationDistance = 0.0
    @Published var preStationDistance = 0.0
    @Published var nextStationDistance = 0.0
    func pointTest(stationName: String, lineName: String){
        StationAPI.getStationPoint(name: stationName, line: lineName) { stationPoint in
            DispatchQueue.main.async {
                self.stationLongitude = stationPoint.response.station.first?.x ?? 0.0
                self.stationLatitude = stationPoint.response.station.first?.y ?? 0.0
                self.preStation = stationPoint.response.station.first?.prev ?? ""
                self.nextStation = stationPoint.response.station.first?.next ?? ""
                self.LatStorage = self.stationLatitude
                self.LongStorage = self.stationLongitude
                if self.preStation != ""{
                    StationAPI.getStationPoint(name: self.preStation, line: lineName) { preStationPoint in
                        DispatchQueue.main.async {
                            self.preStationLongitude = preStationPoint.response.station.first?.x ?? 0.0
                            self.preStationLatitude = preStationPoint.response.station.first?.y ?? 0.0
                            self.preLatStorage = self.preStationLatitude
                            self.preLongStorage = self.preStationLongitude
                            self.preStationStorage = self.preStation
                        }
                    }
                }
                if self.nextStation != ""{
                    StationAPI.getStationPoint(name: self.nextStation, line: lineName) { nextStationPoint in
                        DispatchQueue.main.async {
                            self.nextStationLongitude = nextStationPoint.response.station.first?.x ?? 0.0
                            self.nextStationLatitude = nextStationPoint.response.station.first?.y ?? 0.0
                            self.nextLatStorage = self.nextStationLatitude
                            self.nextLongStorage = self.nextStationLongitude
                            self.nextStationStorage = self.nextStation
                        }
                    }
                }
            }
        }
    }
    func moveTest(stationName: String)
    {
        StationAPI.getGroupStation(name: stationName) { groupStation in
            DispatchQueue.main.sync {
                var i = 0
                let lastStation = groupStation.response.station.last?.line ?? ""
                print(lastStation)
                self.Station = ""
                while(self.Station != lastStation){
                    print(i)
                    self.Station = groupStation.response.station[i].line 
                    self.stationList.append(self.Station)
                    print(self.stationList[i])
                    i = i + 1
                }
            }
        }
    }
    func RemoveStations(){
        self.stationList.removeAll()
    }
    func distance(lat1: Double, lng1: Double, lat2: Double, lng2: Double) -> Double {
      // 緯度経度をラジアンに変換
        let rlat1 = lat1 * (Double.pi) / 180
        let rlng1 = lng1 * (Double.pi) / 180
        let rlat2 = lat2 * (Double.pi) / 180
        let rlng2 = lng2 * (Double.pi) / 180
      // 2点の中心角(ラジアン)を求める
        let a =
        sin(rlat1) * sin(rlat2) +
        cos(rlat1) * cos(rlat2) *
        cos(rlng1 - rlng2)
        let rr = acos(a)
      // 地球赤道半径(メートル)
        let earth_radius = 6378140.0
      // 2点間の距離(メートル)
        let distance = earth_radius * rr
        //let roundDistance = round(distance)
        //return roundDistance
        return distance
    }
}
import Foundation
struct StationAPI {
    // 最寄駅情報取得API
    static func getNearestStation(x: String, y:String, line: String, complecation: @escaping (StationInfo.NearestStation) -> Void) {
        var urlComponents = URLComponents(string: "http://express.heartrails.com/api/getStations")
        urlComponents?.query = "&x=\(x)&y=\(y)"
        let url = urlComponents?.url
        let request = URLRequest(url: url!)
        URLSession.shared.dataTask(with: request) { data, response, error in
            if error != nil {
                print(error ?? "")
            }
            if let data = data {
                let result = try! JSONDecoder().decode(StationInfo.NearestStation.self, from: data)
                complecation(result)
            }
        }.resume()
    }
    // 位置情報取得API
    static func getStationPoint(name: String, line: String, complecation: @escaping (StationInfo.GroupStation) -> Void) {
        var urlComponents = URLComponents(string: "http://express.heartrails.com/api/getStations")
        urlComponents?.query = "&name=\(name)&line=\(line)"
        let url = urlComponents?.url
        let request = URLRequest(url: url!)
        URLSession.shared.dataTask(with: request) { data, response, error in
            print(data ?? "")
            if error != nil {
                print(error ?? "")
            }
            if let data = data
            {
                let result = try! JSONDecoder().decode(StationInfo.GroupStation.self, from: data)
                complecation(result)
            }
        }.resume()
    }
    // 路線情報取得API

    static func getGroupStation(name: String, complecation: @escaping(StationInfo.GroupStation) -> Void) {
        var urlComponents = URLComponents(string: "http://express.heartrails.com/api/getStations")
        urlComponents?.query = "&name=\(name)"
        let url = urlComponents?.url
        let request = URLRequest(url: url!)
        URLSession.shared.dataTask(with: request) { data, response, error in
            print(data ?? "")
            if error != nil
            {
                print(error ?? "")
            }
           if let data = data
            {
               do
               {
                   let result = try JSONDecoder().decode(StationInfo.GroupStation.self, from: data)
                   complecation(result)
                   print(result)
               }
               catch
               {
                   print("駅が見つかりませんでした")
               }
            }
        }.resume()
    }
 
}
struct StationInfo {
    //　最寄駅情報
    struct NearestStation:Codable {
        var response: Station
        struct Station: Codable {
            var station: [StationItem]
        }
        struct StationItem: Codable,PickerItem {
            var name: String
            var prev: String?
            var next: String?
            var x: Double
            var y: Double
            var distance: String
            var postal: String
            var prefecture: String
            var line: String
        }
    }
    
    // 駅情報
    struct GroupStation: Codable
    {
        var response: Station
        struct Station: Codable
        {
            var station: [StationItem]
        }
        struct StationItem: Codable,PickerItem
        {
            var name: String
            var prev: String?
            var next: String?
            var x: Double
            var y: Double
            var postal: String
            var prefecture: String
            var line: String
        }
    }
}
