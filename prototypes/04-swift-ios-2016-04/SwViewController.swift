//
//  SwViewController.swift
//  CVOpenStitch
//
//  Created by Foundry on 04/06/2014.
//  Copyright (c) 2014 Foundry. All rights reserved.
//

import UIKit

class SwViewController: UIViewController, UIScrollViewDelegate {
    
    @IBOutlet var spinner:UIActivityIndicatorView!
    @IBOutlet var imageView:UIImageView?
    @IBOutlet var scrollView:UIScrollView!
    
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        // Custom initialization
    }
    
    required init?(coder aDecoder: NSCoder)
    {
        super.init(coder: aDecoder)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        //stitch()
        timeStamp()
    }
    
    func stitch() {
        self.spinner.startAnimating()
        DispatchQueue.global(priority: DispatchQueue.GlobalQueuePriority.default).async {
            
            let image1 = UIImage(named:"pano_19_16_mid.jpg")
            let image2 = UIImage(named:"pano_19_20_mid.jpg")
            let image3 = UIImage(named:"pano_19_22_mid.jpg")
            let image4 = UIImage(named:"pano_19_25_mid.jpg")
            
            let imageArray:[UIImage?] = [image1,image2,image3,image4]
            
            let stitchedImage:UIImage = CVWrapper.process(with: imageArray) as UIImage
            
            DispatchQueue.main.async {
                NSLog("stichedImage %@", stitchedImage)
                let imageView:UIImageView = UIImageView.init(image: stitchedImage)
                self.imageView = imageView
                self.scrollView.addSubview(self.imageView!)
                self.scrollView.backgroundColor = UIColor.black
                self.scrollView.contentSize = self.imageView!.bounds.size
                self.scrollView.maximumZoomScale = 4.0
                self.scrollView.minimumZoomScale = 0.5
                self.scrollView.delegate = self
                self.scrollView.contentOffset = CGPoint(x: -(self.scrollView.bounds.size.width - self.imageView!.bounds.size.width)/2.0, y: -(self.scrollView.bounds.size.height - self.imageView!.bounds.size.height)/2.0)
                NSLog("scrollview \(self.scrollView.contentSize)")
                self.spinner.stopAnimating()
            }
        }
        
    }
    
    func timeStamp() {
        self.spinner.startAnimating()
        DispatchQueue.global(priority: DispatchQueue.GlobalQueuePriority.default).async {
            
            let image1 = UIImage(named:"IMG_1891.jpg")
            let image2 = UIImage(named:"IMG_1892.jpg")
            let image3 = UIImage(named:"IMG_1893.jpg")
            let image4 = UIImage(named:"IMG_1894.jpg")
            let image5 = UIImage(named:"IMG_1895.jpg")
            let image6 = UIImage(named:"IMG_1896.jpg")
            let image7 = UIImage(named:"IMG_1897.jpg")
            let image8 = UIImage(named:"IMG_1898.jpg")
            let image9 = UIImage(named:"IMG_1899.jpg")
            let image10 = UIImage(named:"IMG_1900.jpg")
            let image11 = UIImage(named:"IMG_1901.jpg")
            let image12 = UIImage(named:"IMG_1902.jpg")
            let image13 = UIImage(named:"IMG_1903.jpg")
            let image14 = UIImage(named:"IMG_1904.jpg")
            let image15 = UIImage(named:"IMG_1905.jpg")
            let image16 = UIImage(named:"IMG_1906.jpg")
            let image17 = UIImage(named:"IMG_1907.jpg")
            let image18 = UIImage(named:"IMG_1908.jpg")
            let image19 = UIImage(named:"IMG_1909.jpg")
            let image20 = UIImage(named:"IMG_1910.jpg")
//            let image21 = UIImage(named:"IMG_1911.jpg")
//            
//            let image1 = UIImage(named:"backgroundCalibration.png")
//            let image2 = UIImage(named:"backgroundCalibration.png")
//            let image3 = UIImage(named:"backgroundCalibration.png")
//            let image4 = UIImage(named:"backgroundCalibration.png")
//            let image5 = UIImage(named:"backgroundCalibration.png")
//            let image6 = UIImage(named:"backgroundCalibration.png")
//            let image7 = UIImage(named:"backgroundCalibration.png")
//            let image8 = UIImage(named:"backgroundCalibration.png")
//            let image9 = UIImage(named:"backgroundCalibration.png")
//            let image10 = UIImage(named:"backgroundCalibration.png")
//            let image11 = UIImage(named:"backgroundCalibration.png")
//            let image12 = UIImage(named:"backgroundCalibration.png")
//            let image13 = UIImage(named:"backgroundCalibration.png")
//            let image14 = UIImage(named:"backgroundCalibration.png")
//            let image15 = UIImage(named:"backgroundCalibration.png")
//            let image16 = UIImage(named:"backgroundCalibration.png")
//            let image17 = UIImage(named:"backgroundCalibration.png")
//            let image18 = UIImage(named:"backgroundCalibration.png")
//            let image19 = UIImage(named:"backgroundCalibration.png")
//            let image20 = UIImage(named:"foregroundCalibrationStraight.png")
//            let image21 = UIImage(named:"foregroundCalibration.png")
//
//            let imageArray:[UIImage!] = [image1,image2,image3,image20]
            let imageArray:[UIImage?] = [image1,image2,image3,image4,image5,image6,image7,image8,image9,image10,image11,image12,image13,image14,image15,image16,image17,image18,image19,image20];//,image21];
//            let imageArray:[UIImage!] = [image1, image5, image8, image11, image15, image18, image21];
            
            let stitchedImage:UIImage = CVWrapper.process(withArrayTS: imageArray) as UIImage
            
            DispatchQueue.main.async {
                NSLog("stampedImage %@", stitchedImage)
                let imageView:UIImageView = UIImageView.init(image: stitchedImage)
                self.imageView = imageView
                self.scrollView.addSubview(self.imageView!)
                self.scrollView.backgroundColor = UIColor.black
                self.scrollView.contentSize = self.imageView!.bounds.size
                self.scrollView.maximumZoomScale = 4.0
                self.scrollView.minimumZoomScale = 0.5
                self.scrollView.delegate = self
                self.scrollView.contentOffset = CGPoint(x: -(self.scrollView.bounds.size.width - self.imageView!.bounds.size.width)/2.0, y: -(self.scrollView.bounds.size.height - self.imageView!.bounds.size.height)/2.0)
                NSLog("scrollview \(self.scrollView.contentSize)")
                self.spinner.stopAnimating()
            }
        }
        
    }

    
    func viewForZooming(in scrollView:UIScrollView) -> UIView? {
        return self.imageView!
    }
    
}
