import 'package:flutter/material.dart';
import '../models/form_data.dart';

class PumpDetailsPage extends StatefulWidget {
  final FormData formData;
  final Function(bool) onPageComplete;

  const PumpDetailsPage({required this.formData, required this.onPageComplete});

  @override
  _PumpDetailsPageState createState() => _PumpDetailsPageState();
}

class _PumpDetailsPageState extends State<PumpDetailsPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _pumpHpCtrl = TextEditingController();
  final TextEditingController _yearInstalledCtrl = TextEditingController();

  final List<String> _pumpTypes = ['Submersible', 'Monoblock', 'Other'];
  final List<String> _motorPhases = ['Single', 'Three'];
  final List<String> _starterTypes = ['Star-Delta', 'DOL', 'Oil Emersed'];
  // In your FormData class, add this field:
  String? existingAutomation = 'No'; // Default value set to "No"

  @override
  void initState() {
    super.initState();
    _loadSavedData();
    // Set default values if not already set
    if (widget.formData.motorPhase == null) {
      widget.formData.motorPhase = 'Three';
    }
    if (widget.formData.starterType == null) {
      widget.formData.starterType = 'Star-Delta';
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updatePageCompletion();
    });
  }

  void _loadSavedData() {
    _pumpHpCtrl.text = widget.formData.pumpHp;
    _yearInstalledCtrl.text = widget.formData.yearInstalled;
  }

  void _saveData() {
    widget.formData.pumpHp = _pumpHpCtrl.text;
    widget.formData.yearInstalled = _yearInstalledCtrl.text;

    _updatePageCompletion();
  }

  void _updatePageCompletion() {
    bool isComplete = widget.formData.pumpType != null &&
        _pumpHpCtrl.text.isNotEmpty &&
        widget.formData.motorPhase != null &&
        widget.formData.starterType != null;
    widget.onPageComplete(isComplete);
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.teal[800]),
      ),
    );
  }

  Future<void> _pickYear() async {
    final DateTime? picked = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: Container(
            height: 300,
            child: YearPicker(
              firstDate: DateTime(1960),
              lastDate: DateTime.now(),
              initialDate: DateTime.now(),
              selectedDate: _yearInstalledCtrl.text.isNotEmpty
                  ? DateTime(int.parse(_yearInstalledCtrl.text))
                  : DateTime.now(),
              onChanged: (DateTime dateTime) {
                Navigator.pop(context);
                setState(() {
                  _yearInstalledCtrl.text = dateTime.year.toString();
                  _saveData();
                });
              },
            ),
          ),
        );
      },
    );
  }
  Widget _buildFieldWithTitle({
    required String title,
    required String hintText,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    bool isRequired = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title + (isRequired ? ' *' : ''),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hintText,
            border: OutlineInputBorder(),
          ),
          keyboardType: keyboardType,
          validator: validator,
          onChanged: (value) => _saveData(),
        ),
        SizedBox(height: 16),
      ],
    );
  }

  Widget _buildToggleOption(String text, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          widget.formData.existingAutomation = text;
          _saveData();
        });
      },
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.transparent,
          borderRadius: text == 'Yes'
              ? BorderRadius.only(topLeft: Radius.circular(4), bottomLeft: Radius.circular(4))
              : BorderRadius.only(topRight: Radius.circular(4), bottomRight: Radius.circular(4)),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Pump Details'),
            SizedBox(height: 20),

            // Pump Type
            Text(
              'Pump Type',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8),
          Container(
            width: 200, // set desired dropdown width
            child: DropdownButtonFormField<String>(
              decoration: InputDecoration(
                hintText: 'Select Pump Type',
                border: OutlineInputBorder(),
              ),
              items: _pumpTypes
                  .map((s) => DropdownMenuItem(
                value: s,
                child: SizedBox(
                  width: 120, // width of each menu item text area
                  child: Text(
                    s,
                    overflow: TextOverflow.ellipsis, // handles long text
                  ),
                ),
              ))
                  .toList(),
              value: widget.formData.pumpType,
              onChanged: (v) {
                setState(() {
                  widget.formData.pumpType = v;
                  _saveData();
                });
              },
              validator: (v) => v == null ? 'Required' : null,
              dropdownColor: Colors.white,
              menuMaxHeight: 200,
            ),
          ),
          SizedBox(height: 20),

            // Pump HP with title above
            _buildFieldWithTitle(
              title: 'Pump HP',
              hintText: 'Enter Pump rating',
              controller: _pumpHpCtrl,
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.isEmpty) return 'Required';
                if (!RegExp(r'^[0-9]+\.?[0-9]*$').hasMatch(v)) return 'Enter valid number only';
                if (double.tryParse(v) == null) return 'Enter valid number';
                return null;
              },
            ),
            SizedBox(height: 20),
            // Button Type Selection
            Text(
              'Button Type',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8),
            Container(
              height: 60,
              padding: EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.formData.buttonType == null || widget.formData.buttonType!.isEmpty
                        ? 'Select Button Type'
                        : widget.formData.buttonType!,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Switch.adaptive(
                    value: widget.formData.buttonType == '3 Button',
                    onChanged: (bool value) {
                      setState(() {
                        widget.formData.buttonType = value ? '3 Button' : '2 Button';
                        _saveData();
                      });
                    },
                    activeColor: Colors.blue,
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // Starter Type with default value
            Text(
              'Starter Type',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            SizedBox(height: 8),
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                hintText: 'Select Starter Type',
                border: OutlineInputBorder(),
              ),
              items: _starterTypes
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              value: widget.formData.starterType ?? 'Star-Delta', // Default to Star-Delta
              onChanged: (v) {
                setState(() {
                  widget.formData.starterType = v;
                  _saveData();
                });
              },
              validator: (v) => v == null ? 'Required' : null,
            ),
            SizedBox(height: 20),

            // Year of Pump Installation with calendar picker
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Year of Pump Installation *',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 8),
                TextFormField(
                  controller: _yearInstalledCtrl,
                  readOnly: true,
                  decoration: InputDecoration(
                    hintText: 'Select installation year',
                    border: OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(Icons.calendar_today),
                      onPressed: _pickYear,
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    return null;
                  },
                  onTap: _pickYear,
                ),
                SizedBox(height: 16),
              ],
            ),
            SizedBox(height: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Any Existing Automation/Panel *',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 8),
                Container(
                  height: 60,
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ],
            ),

          ],
        ),
      ),
    );
  }
}