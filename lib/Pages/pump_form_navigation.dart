

import 'package:flutter/material.dart';
import '../models/form_data.dart';
import '../services/storage_service.dart';
import 'general_info_page.dart';
import 'device_details_page.dart';
import 'pump_details_page.dart';

class PumpFormNavigationPage extends StatefulWidget {
  @override
  _PumpFormNavigationPageState createState() => _PumpFormNavigationPageState();
}

class _PumpFormNavigationPageState extends State<PumpFormNavigationPage> {
  final PageController _pageController = PageController();
  late FormData _formData;
  int _currentPage = 0;
  List<bool> _completedPages = List.filled(3, false);
  bool _isLoading = true;

  // Color constants
  final Color _orange = Color(0xFFFF9800);
  final Color _lightBlue = Color(0xFFE3F2FD);
  final Color _primaryBlue = Color(0xFF2196F3);
  // Updated page titles for 3 pages only
  final List<String> _pageTitles = [
    'General Information',
    'Device Details',
    'Pump Details'
  ];

  // Short names for navigation buttons
  final List<String> _pageShortNames = [
    'General',
    'Device',
    'Pump'
  ];

  @override
  void initState() {
    super.initState();
    _loadFormData();
  }

  Future<void> _loadFormData() async {
    try {
      final data = await StorageService.loadFormData();
      if (mounted) {
        setState(() {
          _formData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _formData = FormData();
          _isLoading = false;
        });
      }
    }
  }

  void _nextPage() {
    if (_currentPage < 2) { // Only 2 pages (0,1,2)
      _pageController.nextPage(
        duration: Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _markPageComplete(int pageIndex, bool complete) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _completedPages[pageIndex] != complete) {
        setState(() {
          _completedPages[pageIndex] = complete;
        });
        _saveFormData();
      }
    });
  }

  Future<void> _saveFormData() async {
    if (!_isLoading) {
      await StorageService.saveFormData(_formData);
    }
  }

  void _submitForm() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Submit Form'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Are you sure you want to submit this installation form?'),
              SizedBox(height: 16),
              Text('Farmer: ${_formData.farmerName ?? "Not provided"}'),
              Text('Mobile: ${_formData.mobile ?? "Not provided"}'),
              Text('Village: ${_formData.village ?? "Not provided"}'),
              SizedBox(height: 16),
              Text('All data will be submitted to the server.',
                  style: TextStyle(fontStyle: FontStyle.italic, color: Colors.green)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _saveFormData();

              // Here you would call your API to submit the form
              // For now, just show success message
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Form submitted successfully!'),
                    backgroundColor: Colors.green,
                  ),
                );

                // Navigate back to dashboard after submission
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: _orange),
            child: Text('Confirm Submit'),
          ),
        ],
      ),
    );
  }

  void _goToPage(int page) {
    _pageController.jumpToPage(page);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pump Installation Form'),
            Text(
              '${_currentPage + 1}/3 - ${_pageTitles[_currentPage]}',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        backgroundColor: _lightBlue,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          // Show submit button only on last page (Pump page)
          if (_currentPage == 2 && !_isLoading)
            IconButton(
              icon: Icon(Icons.send, color: _orange),
              onPressed: _submitForm,
              tooltip: 'Submit Form',
            ),
        ],
      ),
      body: _isLoading
          ? Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(_orange),
        ),
      )
          : Column(
        children: [
          // Top Navigation Section
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _lightBlue,
              border: Border(bottom: BorderSide(color: _orange.withOpacity(0.3))),
            ),
            child: Column(
              children: [
                // Progress indicator for 3 pages
                Row(
                  children: [
                    ...List.generate(3, (index) {
                      return Expanded(
                        child: Container(
                          margin: EdgeInsets.symmetric(horizontal: 1),
                          height: 6,
                          decoration: BoxDecoration(
                            color: _currentPage >= index
                                ? (_completedPages[index] ? _orange : _orange.withOpacity(0.6))
                                : Colors.grey[300],
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
                SizedBox(height: 12),

                // Quick Page Navigation Buttons for 3 pages
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (int i = 0; i < 3; i++) ...[
                        if (i > 0) SizedBox(width: 6),
                        _buildPageButton(i, _pageShortNames[i]),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: 8),

                // Main Navigation Buttons
                Row(
                  children: [
                    // Previous Button - Disabled on first page
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _currentPage > 0 ? _previousPage : null,
                        icon: Icon(Icons.arrow_back, size: 18, color: _currentPage > 0 ? _orange : Colors.grey),
                        label: Text('Previous', style: TextStyle(color: _currentPage > 0 ? _orange : Colors.grey)),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(color: _currentPage > 0 ? _orange : Colors.grey),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    // Next/Submit Button
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _currentPage < 2 ? _nextPage : _submitForm,
                        icon: Icon(
                          _currentPage == 2 ? Icons.send : Icons.arrow_forward,
                          size: 18,
                        ),
                        label: Text(_currentPage == 2 ? 'Submit Form' : 'Next'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryBlue,
                          padding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // PageView with only 3 pages
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: NeverScrollableScrollPhysics(),
              onPageChanged: (int page) {
                setState(() {
                  _currentPage = page;
                });
              },
              children: [
                GeneralInfoPage(
                  formData: _formData,
                  onPageComplete: (complete) => _markPageComplete(0, complete),
                ),
                DeviceDetailsPage(
                  formData: _formData,
                  onPageComplete: (complete) => _markPageComplete(1, complete),
                ),
                PumpDetailsPage(
                  formData: _formData,
                  onPageComplete: (complete) => _markPageComplete(2, complete),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageButton(int pageIndex, String label) {
    bool isCurrentPage = _currentPage == pageIndex;
    bool isCompleted = _completedPages[pageIndex];

    return OutlinedButton(
      onPressed: () => _goToPage(pageIndex),
      style: OutlinedButton.styleFrom(
        backgroundColor: isCurrentPage
            ? _orange.withOpacity(0.1)
            : (isCompleted ? _orange.withOpacity(0.1) : null),
        side: BorderSide(
          color: isCurrentPage
              ? _orange
              : (isCompleted ? _orange : Colors.grey),
        ),
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isCompleted) Icon(Icons.check_circle, size: 12, color: _orange),
          if (isCompleted) SizedBox(width: 2),
          Text(
            '$label',
            style: TextStyle(
              fontSize: 10,
              color: isCurrentPage ? _orange : (isCompleted ? _orange : Colors.grey),
              fontWeight: isCurrentPage ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}








// import 'package:flutter/material.dart';
// import 'package:my_app/Pages/technician_details_page.dart';
// import '../models/form_data.dart';
// import '../services/storage_service.dart';
// import 'app_login_page.dart';
// import 'discharge_measurement_page.dart';
// import 'farmer_confirmation_page.dart';
// import 'general_info_page.dart';
// import 'device_details_page.dart';
// import 'installation_work_page.dart';
// import 'pump_details_page.dart';
// import 'electrical_details_page.dart';
// import 'agricultural_details_page.dart';
//
// class PumpFormNavigationPage extends StatefulWidget {
//   @override
//   _PumpFormNavigationPageState createState() => _PumpFormNavigationPageState();
// }
//
// class _PumpFormNavigationPageState extends State<PumpFormNavigationPage> {
//   final PageController _pageController = PageController();
//   late FormData _formData;
//   int _currentPage = 0;
//   // FIX 1: Update completedPages to have 10 entries
//   List<bool> _completedPages = List.filled(10, false);
//   bool _isLoading = true;
//
//   // === COLOR CONSTANTS ===
//   final Color _lightBlue = Color(0xFFE3F2FD);
//   final Color _primaryBlue = Color(0xFF2196F3);
//   final Color _darkBlue = Color(0xFF1976D2);
//   final Color _orange = Color(0xFFFF9800);
//   final Color _darkOrange = Color(0xFFF57C00);
//
//   // FIX 2: Updated page titles with all 10 pages
//   final List<String> _pageTitles = [
//     'General Information',
//     'Device Details',
//     'Pump Details',
//     'Electrical Measurements',
//     'Agricultural Details',
//     'Discharge Measurement',
//     'App Login Details',
//     'Installation Work',
//     'Farmer Confirmation',
//     'Technician Details'
//   ];
//
//   // FIX 3: Short names for navigation buttons
//   final List<String> _pageShortNames = [
//     'General',
//     'Device',
//     'Pump',
//     'Electrical',
//     'Agricultural',
//     'Discharge',
//     'App Login',
//     'Installation',
//     'Farmer Confirm',
//     'Technician'
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//     _loadFormData();
//   }
//
//   Future<void> _loadFormData() async {
//     try {
//       final data = await StorageService.loadFormData();
//       if (mounted) {
//         setState(() {
//           _formData = data;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _formData = FormData();
//           _isLoading = false;
//         });
//       }
//     }
//   }
//
//   Future<void> _saveFormData() async {
//     if (!_isLoading) {
//       await StorageService.saveFormData(_formData);
//     }
//   }
//
//   // FIX 4: Update nextPage to go up to page 9 (10 pages total, 0-9)
//   void _nextPage() {
//     if (_currentPage < 9) {
//       _pageController.nextPage(
//         duration: Duration(milliseconds: 400),
//         curve: Curves.easeInOut,
//       );
//     }
//   }
//
//   // FIX 5: Update previousPage to start from page 0
//   void _previousPage() {
//     if (_currentPage > 0) {
//       _pageController.previousPage(
//         duration: Duration(milliseconds: 400),
//         curve: Curves.easeInOut,
//       );
//     }
//   }
//
//   void _markPageComplete(int pageIndex, bool complete) {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (mounted && _completedPages[pageIndex] != complete) {
//         setState(() {
//           _completedPages[pageIndex] = complete;
//         });
//         _saveFormData();
//       }
//     });
//   }
//
//   void _submitForm() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Form Submission'),
//         content: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text('All data will be submitted.'),
//               SizedBox(height: 16),
//               Text('Farmer: ${_formData.farmerName}'),
//               Text('District: ${_formData.district}'),
//               Text('Village: ${_formData.village}'),
//               SizedBox(height: 16),
//               Text('Form data saved locally and ready for submission.',
//                   style: TextStyle(fontStyle: FontStyle.italic, color: Colors.green)),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(context);
//               await _saveFormData();
//               if (mounted) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Text('Form submitted successfully!'),
//                     backgroundColor: Colors.green,
//                   ),
//                 );
//               }
//             },
//             child: Text('Confirm Submit'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _clearForm() async {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Clear Form'),
//         content: Text('Are you sure you want to clear all form data?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//             onPressed: () async {
//               Navigator.pop(context);
//               await StorageService.clearFormData();
//               if (mounted) {
//                 setState(() {
//                   _formData = FormData();
//                   _completedPages = List.filled(10, false);
//                   _currentPage = 0;
//                 });
//                 _pageController.jumpToPage(0);
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text('Form data cleared!')),
//                 );
//               }
//             },
//             child: Text('Clear'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _goToPage(int page) {
//     _pageController.jumpToPage(page);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('Pump Installation Form'),
//             // FIX 6: Update page indicator to show 10 pages
//             Text(
//               '${_currentPage + 1}/10 - ${_pageTitles[_currentPage]}',
//               style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
//             ),
//           ],
//         ),
//         actions: [
//           // FIX 7: Show submit button on last page (page 9)
//           if (_currentPage == 9 && !_isLoading)
//             IconButton(
//               icon: Icon(Icons.send),
//               onPressed: _submitForm,
//               tooltip: 'Submit Form',
//             ),
//           PopupMenuButton(
//             itemBuilder: (context) => [
//               PopupMenuItem(
//                 child: Text('Clear Form'),
//                 onTap: _clearForm,
//               ),
//             ],
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? Center(child: CircularProgressIndicator())
//           : Column(
//         children: [
//           // Top Navigation Section
//           Container(
//             padding: EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: _lightBlue,
//               border: Border(bottom: BorderSide(color: _primaryBlue.withOpacity(0.3))),
//             ),
//             child: Column(
//               children: [
//                 // FIX 8: Progress indicator for 10 pages
//                 Row(
//                   children: [
//                     ...List.generate(10, (index) {
//                       return Expanded(
//                         child: Container(
//                           margin: EdgeInsets.symmetric(horizontal: 1),
//                           height: 6,
//                           decoration: BoxDecoration(
//                             color: _currentPage >= index
//                                 ? (_completedPages[index] ? _orange : _primaryBlue)
//                                 : Colors.grey[300],
//                             borderRadius: BorderRadius.circular(3),
//                           ),
//                         ),
//                       );
//                     }),
//                   ],
//                 ),
//                 SizedBox(height: 12),
//
//                 // FIX 9: Quick Page Navigation Buttons for all 10 pages
//                 SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: Row(
//                     children: [
//                       for (int i = 0; i < 10; i++) ...[
//                         if (i > 0) SizedBox(width: 6),
//                         _buildPageButton(i, _pageShortNames[i]),
//                       ],
//                     ],
//                   ),
//                 ),
//                 SizedBox(height: 8),
//
//                 // FIX 10: Main Navigation Buttons updated for 10 pages
//                 Row(
//                   children: [
//                     Expanded(
//                       child: OutlinedButton.icon(
//                         onPressed: _currentPage > 0 ? _previousPage : null,
//                         icon: Icon(Icons.arrow_back, size: 18, color: _primaryBlue),
//                         label: Text('Previous', style: TextStyle(color: _primaryBlue)),
//                         style: OutlinedButton.styleFrom(
//                           padding: EdgeInsets.symmetric(vertical: 12),
//                           side: BorderSide(color: _primaryBlue),
//                         ),
//                       ),
//                     ),
//                     SizedBox(width: 12),
//                     Expanded(
//                       child: ElevatedButton.icon(
//                         // FIX 11: Enable next until last page, then show submit
//                         onPressed: _currentPage < 9 ? _nextPage : _submitForm,
//                         icon: Icon(
//                           _currentPage == 9 ? Icons.send : Icons.arrow_forward,
//                           size: 18,
//                         ),
//                         label: Text(_currentPage == 9 ? 'Submit Form' : 'Next'),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: _currentPage == 9 ? _orange : _primaryBlue,
//                           padding: EdgeInsets.symmetric(vertical: 12),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//
//           // PageView with all 10 pages
//           Expanded(
//             child: PageView(
//               controller: _pageController,
//               physics: NeverScrollableScrollPhysics(),
//               onPageChanged: (int page) {
//                 setState(() {
//                   _currentPage = page;
//                 });
//               },
//               children: [
//                 GeneralInfoPage(
//                   formData: _formData,
//                   onPageComplete: (complete) => _markPageComplete(0, complete),
//                 ),
//                 DeviceDetailsPage(
//                   formData: _formData,
//                   onPageComplete: (complete) => _markPageComplete(1, complete),
//                 ),
//                 PumpDetailsPage(
//                   formData: _formData,
//                   onPageComplete: (complete) => _markPageComplete(2, complete),
//                 ),
//                 ElectricalDetailsPage(
//                   formData: _formData,
//                   onPageComplete: (complete) => _markPageComplete(3, complete),
//                 ),
//                 // AgriculturalDetailsPage(
//                 //   formData: _formData,
//                 //   onPageComplete: (complete) => _markPageComplete(4, complete),
//                 // ),
//                 // DischargeMeasurementPage(
//                 //   formData: _formData,
//                 //   onPageComplete: (complete) => _markPageComplete(5, complete),
//                 // ),
//                 // AppLoginPage(
//                 //   formData: _formData,
//                 //   onPageComplete: (complete) => _markPageComplete(6, complete),
//                 // ),
//                 // InstallationWorkPage(
//                 //   formData: _formData,
//                 //   onPageComplete: (complete) => _markPageComplete(7, complete),
//                 // ),
//                 // FarmerConfirmationPage(
//                 //   formData: _formData,
//                 //   onPageComplete: (complete) => _markPageComplete(8, complete),
//                 // ),
//                 // TechnicianDetailsPage(
//                 //   formData: _formData,
//                 //   onPageComplete: (complete) => _markPageComplete(9, complete),
//                 // ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPageButton(int pageIndex, String label) {
//     bool isCurrentPage = _currentPage == pageIndex;
//     bool isCompleted = _completedPages[pageIndex];
//
//     return OutlinedButton(
//       onPressed: () => _goToPage(pageIndex),
//       style: OutlinedButton.styleFrom(
//         backgroundColor: isCurrentPage
//             ? _primaryBlue.withOpacity(0.1)
//             : (isCompleted ? _orange.withOpacity(0.1) : null),
//         side: BorderSide(
//           color: isCurrentPage
//               ? _primaryBlue
//               : (isCompleted ? _orange : Colors.grey),
//         ),
//         padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           if (isCompleted) Icon(Icons.check_circle, size: 12, color: _orange),
//           if (isCompleted) SizedBox(width: 2),
//           Text(
//             '$label',
//             style: TextStyle(
//               fontSize: 10,
//               color: isCurrentPage ? _primaryBlue : (isCompleted ? _orange : Colors.grey),
//               fontWeight: isCurrentPage ? FontWeight.bold : FontWeight.normal,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }