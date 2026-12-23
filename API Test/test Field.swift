import Foundation
import UIKit

protocol PickerItem {
    // 駅名
    var name: String { get }
    // 路線名
    var line: String { get }
    // 経度と緯度　座標
    var x: Double { get }
    var y: Double { get }
}
protocol TestItem
{
    //駅名
    var title: String {get}
    //経度
    var long: Double {get}
    //緯度
    var lat: Double {get}
}

final class PickerTextField: UITextField {
    private var selectRow: Int = 0
    private var dataList = [PickerItem]()
    var callback: ((PickerItem) -> Void)?
    
    func setup<T: PickerItem>(list: [T]) {
        guard !list.isEmpty else {
            return
        }
        self.dataList = list
        self.text = list.first?.name ?? ""
        self.inputView = createPickerView()
        self.inputAccessoryView = createAccessoryView()
        self.sizeToFit()
    }
    
    func createAccessoryView() -> UIToolbar {
        let toolbar = UIToolbar(frame: CGRect(x: 0, y: 0, width: 0, height: 50))
        let done = UIBarButtonItem(title: "done", style: .done, target: self, action: #selector(done))
        let cancel = UIBarButtonItem(title: "cancel", style: .done, target: self, action: #selector(cancel))
        let flexibleItem = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        toolbar.setItems([cancel,flexibleItem,done], animated: true)
        return toolbar
    }
    func selectData() -> PickerItem{
        return dataList[selectRow]
    }
    
    @objc func done() {
        self.endEditing(true)
        self.callback?(selectData())
    }
    @objc func cancel() {
        self.text = ""
        self.endEditing(true)
    }
    
    func createPickerView() -> UIPickerView {
        let pickerView = UIPickerView()
        pickerView.delegate = self
        pickerView.dataSource = self
        return pickerView
    }
}

extension PickerTextField: UIPickerViewDataSource {
    // ビッカーの列の数
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
}

extension PickerTextField: UIPickerViewDelegate {
    // データ個数
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return dataList.count
    }
    // 選択された文字
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return dataList[row].name
    }
    // 選択された時
    // 選択されているものを保持する
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        self.text = dataList[row].name
        self.selectRow = row
    }
}
