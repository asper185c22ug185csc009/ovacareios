//
//  ApiList.swift
//  ovacare
//
//  Created by SAIL01 on 26/12/25.
//
import UIKit
		
struct ServiceApi {
    
    static let BaseUrl = "http://localhost/ovacare_api/"
    
    static let Login = BaseUrl+"login.php"
    
    static let Signup = BaseUrl+"signup.php"
    
    static let ForgotPassword = BaseUrl+"reset_password.php"
    
    static let savePatientDetails = BaseUrl+"patient_details.php"
    
    static let RecordProgress = BaseUrl+"submit_daily_progress.php"

    
    static let MenstrualCalendar = BaseUrl+"submit_calendar.php"
    
    static let UploadReport = BaseUrl+"upload_report.php"
    
    static let UpdateProfile = BaseUrl+"update_profile.php"
    
    static let FetchProfile = BaseUrl+"get_profile.php"
    
    static let BookAppointment = BaseUrl+"appoinmentsubmit.php"
    
    static let GetNotifications = BaseUrl+"get_notification.php"
    
    static let MarkNotificationRead = BaseUrl+"make_notification.php"
    
    static let GetDoctorAppointments = BaseUrl+"doctor_view_appointments.php"
    
    static let getProgress = BaseUrl+"get_progress.php"
    
    static let getAllPatients = BaseUrl+"get_doctorsidedetails.php"
    
    static let getPatientReports = BaseUrl + "doctor_view_reports.php"
    
    static let getVideos = BaseUrl + "get_videos.php"
    
    static let getPatientProgress = BaseUrl + "doctor_view_progress.php"
    
    static let fetchCycleDates = BaseUrl + "doctor_view_calendar.php"
    
    static let UpdateAppointmentStatus = BaseUrl + "update_appointment_status.php"


}
