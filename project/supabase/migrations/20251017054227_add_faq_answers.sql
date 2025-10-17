/*
  # Add FAQ Answers Support

  ## 1. Schema Changes
    - Add `answer` column to `faq_templates` table to store predefined answers
    - Update existing FAQ questions with comprehensive answers

  ## 2. Data Population
    - Insert 15 common customer support questions with detailed answers
    - Questions cover returns, shipping, payments, product info, and account management
    - Answers reference industry standards (similar to major e-commerce platforms)

  ## 3. Important Notes
    - Predefined answers will be shown instantly for FAQ questions
    - AI will still handle custom questions using website content
*/

-- Add answer column to faq_templates
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_name = 'faq_templates' AND column_name = 'answer'
  ) THEN
    ALTER TABLE faq_templates ADD COLUMN answer text;
  END IF;
END $$;

-- Clear existing FAQs
DELETE FROM faq_templates;

-- Insert 15 comprehensive FAQs with predefined answers
INSERT INTO faq_templates (question, answer, category, display_order, is_active) VALUES

('What is your return policy?', 
'We offer a 7-day return policy from the date of delivery. To be eligible for a return:

• The product must be unused and in the same condition as received
• Original packaging, tags, and labels must be intact
• Invoice or proof of purchase is required
• Certain items like intimate wear, perfumes, and customized products are non-returnable

To initiate a return, visit your Orders page and select "Return". Our team will schedule a pickup within 2-3 business days. Refunds are processed within 7-10 business days after quality check.',
'Returns & Refunds', 1, true),

('How long does shipping take?',
'Shipping times vary based on your location:

• Metro Cities: 2-4 business days
• Tier 2 Cities: 3-5 business days
• Tier 3 Cities & Rural Areas: 5-7 business days

We offer FREE shipping on orders above $50. For orders below $50, standard shipping fee of $5 applies. Express shipping (1-2 days delivery) is available for $15 in select cities.

You will receive tracking information via email/SMS once your order is shipped.',
'Shipping', 2, true),

('What payment methods do you accept?',
'We accept all major payment methods:

• Credit/Debit Cards (Visa, Mastercard, American Express, Rupay)
• Net Banking (all major banks)
• UPI (Google Pay, PhonePe, Paytm, etc.)
• Digital Wallets (Paytm, Mobikwik, Amazon Pay)
• Cash on Delivery (COD) - available for orders under $500
• EMI options available on purchases above $300

All transactions are 100% secure and encrypted. We never store your card information.',
'Payment', 3, true),

('How do I track my order?',
'Tracking your order is easy:

1. Log in to your account and go to "My Orders"
2. Click on the order you want to track
3. View real-time tracking status and expected delivery date

You can also track using the tracking link sent to your email/SMS. The tracking ID can be used on our courier partner''s website for detailed location updates.

Order Status Meanings:
• Order Confirmed - Payment successful, preparing for dispatch
• Shipped - Package handed to courier
• Out for Delivery - Package will arrive today
• Delivered - Package successfully delivered',
'Orders', 4, true),

('Can I cancel my order?',
'Yes, you can cancel orders before they are shipped:

• Log in and go to "My Orders"
• Select the order and click "Cancel Order"
• Choose cancellation reason and confirm

Orders can be cancelled free of charge if not yet shipped. Once shipped, you can refuse delivery or use our return process.

Refund for cancelled orders:
• Prepaid Orders: Refunded to original payment method within 5-7 business days
• COD Orders: No charges applicable',
'Orders', 5, true),

('Do you ship internationally?',
'Currently, we ship to select international locations:

Available Countries: USA, Canada, UK, Australia, UAE, Singapore, and 25+ more countries.

International Shipping Details:
• Delivery Time: 7-15 business days
• Shipping Cost: Calculated at checkout based on weight and destination
• Customs & Duties: May apply based on destination country (paid by recipient)
• Tracking: Available for all international orders

Some products may not be eligible for international shipping due to customs regulations. Please check product page for availability.',
'Shipping', 6, true),

('How do I change my delivery address?',
'You can change the delivery address before the order is shipped:

1. Go to "My Orders" section
2. Select the order
3. Click "Edit Address"
4. Enter new address and save

Note: Address cannot be changed once the order is shipped. In this case, please contact our customer support immediately. We''ll coordinate with the courier to update the address (may incur additional charges).

Pro Tip: Save multiple addresses in your account for faster checkout!',
'Orders', 7, true),

('What if I receive a damaged or wrong product?',
'We sincerely apologize for any inconvenience. Here''s what to do:

1. Do not accept delivery if package appears damaged
2. If already accepted, take photos/videos of the product and packaging
3. Contact us within 48 hours via:
   • Customer Support Chat
   • Email: support@example.com
   • Phone: 1-800-XXX-XXXX

We will:
• Arrange immediate pickup at no cost
• Process replacement or full refund
• Priority shipping for replacement

For wrong products, we''ll arrange return pickup and send the correct item with express shipping at no extra charge.',
'Returns & Refunds', 8, true),

('How do I apply a coupon code?',
'Applying coupon codes is simple:

1. Add items to cart and proceed to checkout
2. On payment page, find "Apply Coupon" section
3. Enter coupon code and click "Apply"
4. Discount will be reflected in final amount

Important Notes:
• Only one coupon per order
• Cannot be combined with other offers
• Check coupon validity and terms
• Some products may be excluded from coupons
• Expired coupons cannot be applied

Check our Offers page for current promotions and exclusive deals!',
'Payment', 9, true),

('Is my payment information secure?',
'Absolutely! Your security is our top priority:

Security Measures:
• 256-bit SSL encryption for all transactions
• PCI DSS Level 1 certified payment gateway
• We never store your card CVV
• Two-factor authentication available
• Regular security audits

Your Payment Data:
• Credit/Debit card info is not stored on our servers
• Processed through secure payment partners (Razorpay/Stripe)
• Tokenization used for saved cards
• No employee has access to your card details

Look for the padlock icon in your browser to confirm secure connection.',
'Payment', 10, true),

('How do I create an account?',
'Creating an account takes less than a minute:

1. Click "Sign Up" in top right corner
2. Enter email address and create password (minimum 8 characters)
3. Verify your email via link sent to inbox
4. Complete profile (optional but recommended)

Or Sign Up Using:
• Google Account
• Facebook Account
• Phone Number (OTP verification)

Benefits of Creating Account:
• Faster checkout
• Order tracking
• Wishlist and saved items
• Exclusive member offers
• Easy returns and refunds',
'Account', 11, true),

('Do you offer EMI options?',
'Yes! We offer flexible EMI options on purchases above $300:

Available EMI Plans:
• 3 months - No Cost EMI
• 6 months - No Cost EMI
• 9 months - Interest charges apply
• 12 months - Interest charges apply

Eligible Cards:
• All major credit cards (HDFC, ICICI, SBI, Axis, Kotak, etc.)
• Select debit cards

How to Avail:
1. Select EMI option at checkout
2. Choose your plan
3. Complete payment
4. EMI will be processed by your bank

Note: EMI availability depends on your bank and card eligibility. Minimum transaction amount may vary by bank.',
'Payment', 12, true),

('What is your exchange policy?',
'We offer hassle-free exchanges within 7 days:

Eligible Items:
• Size/fit issues (clothing, footwear)
• Color preference
• Product must be unused with original tags

Exchange Process:
1. Go to "My Orders" and select item
2. Choose "Exchange" option
3. Select reason and new size/color
4. Schedule pickup
5. Receive replacement within 5-7 days

Notes:
• Free exchange for size/color issues
• Product must be in original condition
• Exchange subject to availability
• Some categories may not be eligible

For products bought on sale, please check specific exchange terms.',
'Returns & Refunds', 13, true),

('How long does refund take?',
'Refund processing times vary by payment method:

Credit/Debit Cards: 5-7 business days
• Refunded to original card
• Bank processing may take additional 2-3 days

UPI/Wallets: 2-4 business days
• Instant refund initiation
• Shows in source account within 2-4 days

Net Banking: 5-7 business days
• Credited to source bank account

COD Orders: 7-10 business days
• Refunded via bank transfer (provide account details)

Refund Timeline:
• Return pickup: 2-3 days
• Quality check: 1-2 days
• Refund initiation: 1 day
• Bank processing: As per above timelines

You''ll receive email/SMS updates at each stage.',
'Returns & Refunds', 14, true),

('How can I contact customer support?',
'We''re here to help 24/7! Multiple ways to reach us:

Chat Support: (Fastest)
• Click the chat icon (bottom-right)
• Average response time: Under 2 minutes
• Available 24/7

Email: support@example.com
• Response within 24 hours
• Include order number for faster resolution

Phone: 1-800-XXX-XXXX
• Monday-Saturday: 9 AM - 9 PM
• Sunday: 10 AM - 6 PM

Social Media:
• Twitter: @exampleSupport
• Facebook: /exampleSupport
• Instagram: @exampleStore

Help Center:
• Browse FAQs and guides
• Self-service order management
• Video tutorials

We typically resolve 90% of queries within 24 hours!',
'Support', 15, true);
