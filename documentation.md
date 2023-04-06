<!-- https://betterprogramming.pub/building-a-chatgpt-powered-markdown-documentation-in-no-time-50e308f9038e -->
# Yunoo is an Ecommerce solution that helps you setup an e-shop to start selling courses and trainings in no time.

1. Products
Navigate to your products dashboard /admin/products. You can create/show/edit/delete a product.
a. to show all details about a product, click on the line of the product you're interested in
b. to create a product, click Create a product at the top right corner of the screen
A. Fields
- Catégories, You can associate the product with one or many categories (you can create categories on the categories tab /admin/categories)
- Lms Object associated this is the object from your LMS that you want to give access to your customers :
a. 360Learning
If you are using 360Learning, this can be :
- a Program
- a Path
- a Group
b. RiseUp
If you are using RiseUp, this can be :
- A training
- a Group
c. Moodle
If you are using Moodle, this can be :
- A course

- Session selection mode
This field will appear if :
- You've selected a "sessionable", meaning an item that has sessions, at the step Lms Object associated.
You can choose between the following options :
- Not Applicable this will not do anything. For Instance, if you are using RiseUp as your LMS and you've selected a training as the Lms Object associated. The user will simply be added to the training.
-  automatic_earliest_start_date_with_future_end_date : This will automatically add the user that buys the product to the session with the earliest start date and with a future end date. The product page will display a "Buy now button", and the user won't be able to pick a specific session.
- automatic_next_earliest_future_start_date :This will automatically add the user that buys the product to the session with the earliest future start date. The product page will display a "Buy now button", and the user won't be able to pick a specific session.
- display_sessions_with_future_end_date : The product page will display a "pick your session" button that will show all sessions available that have a future end date. The user will be able to pick the session that works for them.
- display_sessions_with_future_start_date : The product page will display a "pick your session" button that will show all sessions available that have a future start date. The user will be able to pick the session that works for them.
- custom : The product page will display a "pick your session" button that will show up sessions available. You will be able to decide which sessions are available to pick by filling either :
- If your LMS is 360Learning :
  - path_sessions field if Lms associated object is a Path
  - sessions field if Lms Associated object is a Program
- If your LMS is RiseUp :
  - sessionGroup field if Lms associated object is a Training

- Groups : You can select here any number of Groups you want the user to be added to when he purchases the product

 The user will be able to pick the session that works for them.
