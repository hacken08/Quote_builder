import 'package:flutter/material.dart';
import 'package:quote_builder/utils.dart';

class QuoteFormPage extends StatefulWidget {
  const QuoteFormPage({super.key});

  @override
  _QuoteFormPageState createState() => _QuoteFormPageState();
}

class _QuoteFormPageState extends State<QuoteFormPage> {
  final _clientNameController = TextEditingController();
  final _clientAddressController = TextEditingController();
  final _clientReferenceController = TextEditingController();

  List<LineItem> lineItems = [LineItem()];

  void _addLineItem() {
    setState(() => lineItems.add(LineItem()));
  }

  void _removeLineItem(int index) {
    if (lineItems.length > 1) {
      setState(() => lineItems.removeAt(index));
    }
  }

  Widget _buildLineItemRow(int index) {
    final LineItem item = lineItems[index];
    double perTotalItem = item.itemTotal();

    return Card(
      margin: EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Product/Services ${index + 1}',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _removeLineItem(index),
                  tooltip: 'Remove item',
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: item.nameController,
              onChanged: (value) =>
                  setState(() => perTotalItem = item.itemTotal()),
              decoration: InputDecoration(
                labelText: 'Product/Service Name *',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) =>
                        setState(() => perTotalItem = item.itemTotal()),
                    controller: item.qtyController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Quantity *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    onChanged: (value) =>
                        setState(() => perTotalItem = item.itemTotal()),
                    controller: item.rateController,
                    keyboardType:
                        TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Rate *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: (value) =>
                        setState(() => perTotalItem = item.itemTotal()),
                    controller: item.discountController,
                    keyboardType:
                        TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Discount',
                      hintText: 'Optional',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    onChanged: (value) =>
                        setState(() => perTotalItem = item.itemTotal()),
                    controller: item.taxController,
                    keyboardType:
                        TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Tax %',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text('Per-item subtotal: $perTotalItem'),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    double totalTax = 0.0;
    double subTotal = 0.0;

    for (var item in lineItems) {
      double tax = double.tryParse(item.taxController.text) ?? 0;
      double qty = double.tryParse(item.qtyController.text) ?? 0;
      double rate = double.tryParse(item.rateController.text) ?? 0;
      double discoun = double.tryParse(item.discountController.text) ?? 0;

      double itemSubtotal = ((rate - discoun) * qty);
      double taxAmount = itemSubtotal * (tax / 100);

      setState(() {
        totalTax += taxAmount;
        subTotal += itemSubtotal;
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Quotation Builder'),
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- Client Information ------------
              Text(
                'Client Info',
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _clientNameController,
                decoration: InputDecoration(
                  labelText: 'Client Name *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _clientAddressController,
                decoration: InputDecoration(
                  labelText: 'Client Address *',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _clientReferenceController,
                decoration: InputDecoration(
                  labelText: 'Reference',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // ---------- Product items ------------
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: lineItems.length,
                itemBuilder: (_, index) => _buildLineItemRow(index),
              ),
              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ElevatedButton.icon(
                    onPressed: _addLineItem,
                    icon: Icon(Icons.add),
                    label: Text('Add Line Item'),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Subtotal: $subTotal'),
                      Text('Total Tax: $totalTax'),
                      Text(
                        'Grand Total: ${subTotal + totalTax}',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 16,
                        ),
                      )
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // ------ preview button ---------
              Container(
                height: 50,
                width: size.width,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: InkWell(
                  onTap: () => showQuotePreviewAndExport(
                    lineItems: lineItems,
                    subtotal: subTotal,
                    totalTax: totalTax,
                    grandTotal: subTotal + totalTax,
                    clientNameController: _clientNameController,
                    clientAddressController: _clientAddressController,
                    clientReferenceController: _clientReferenceController,
                  ),
                  child: Center(
                    child: Text(
                      "Preview",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LineItem {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController qtyController = TextEditingController();
  final TextEditingController rateController = TextEditingController();
  final TextEditingController discountController = TextEditingController();
  final TextEditingController taxController = TextEditingController();

  double itemTotal() {
    double? qty = double.tryParse(qtyController.text) ?? 0;
    double? rate = double.tryParse(rateController.text) ?? 0;
    double discount = double.tryParse(discountController.text) ?? 0;
    // double? taxInPercent = double.tryParse(taxController.text) ?? 0;

    double subTotal = (rate - discount) * qty;
    return subTotal;
  }
}
