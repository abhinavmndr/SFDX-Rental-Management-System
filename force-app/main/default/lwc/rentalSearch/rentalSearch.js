import { LightningElement, track } from 'lwc';
import fetchRentals from '@salesforce/apex/StreetEasyRentalService.fetchRentals';

export default class RentalSearch extends LightningElement {
    @track location = '';
    @track minPrice = '';
    @track maxPrice = '';
    @track beds = 'any';
    @track baths = 'any';
    @track sortBy = 'Default';
    @track isFilterModalOpen = false;
    @track rentals = [];
    @track selectedRental = null;
    @track isModalOpen = false; // ✅ Controls modal visibility
    @track showFlow = false;
    flowStarted = false;



    bedOptions = [
        { label: 'Any', value: 'any' },
        { label: 'Studio', value: 'studio' },
        { label: '1', value: '1' },
        { label: '1+', value: '1_plus' },
        { label: '2', value: '2' },
        { label: '2+', value: '2_plus' },
        { label: '3', value: '3' },
        { label: '3+', value: '3_plus' },
        { label: '4+', value: '4_plus' },
    ];

    bathOptions = [
        { label: 'Any', value: 'any' },
        { label: '1+', value: '1_plus' },
        { label: '1.5+', value: '1point5_plus' },
        { label: '2+', value: '2_plus' },
        { label: '3+', value: '3_plus' },
    ];

    sortOptions = [
        { label: 'Default', value: 'Default' },
        { label: 'Newest', value: 'Newest' },
        { label: 'Recently Updated', value: 'Recently_updated' },
        { label: 'Most Expensive', value: 'Most_expensive' },
        { label: 'Least Expensive', value: 'Least_expensive' },
        { label: 'Largest', value: 'Largest' },
        { label: 'Smallest', value: 'Smallest' },
    ];

    handleLocationChange(event) {
        this.location = event.target.value;
    }

    handleMinPriceChange(event) {
        this.minPrice = event.target.value;
    }

    handleMaxPriceChange(event) {
        this.maxPrice = event.target.value;
    }

    handleBedsChange(event) {
        this.beds = event.detail.value;
    }

    handleBathsChange(event) {
        this.baths = event.detail.value;
    }

    handleSortChange(event) {
        this.sortBy = event.detail.value;
    }

    openFilterModal() {
        this.isFilterModalOpen = true;
    }

    closeFilterModal() {
        this.isFilterModalOpen = false;
    }

    handleViewDetails(event) {
        const rentalId = event.target.dataset.id;
        this.selectedRental = this.rentals.find(r => r.id === rentalId);
        this.isModalOpen = true;
    }

    closeModal() {
        this.isModalOpen = false;
        this.selectedRental = null; // Optional: clear selection
    }

    handleApply() {
        this.showFlow = true;
    }

    handleFlowStatusChange(event) {
        if (event.detail.status === 'FINISHED') {
            this.showFlow = false;
        }
    }

    get flowInputVariables() {
        return [
            {
                name: 'varRentalId',
                type: 'String',
                value: this.selectedRental.id
            },
            {
                name: 'varBaths',
                type: 'Number',
                value: this.selectedRental.baths
            },
            {
                name: 'varBeds',
                type: 'Number',
                value: this.selectedRental.beds
            },
            {
                name: 'varRentalName',
                type: 'String',
                value: this.selectedRental.name
            },
            {
                name: 'varAddress',
                type: 'String',
                value: this.selectedRental.address
            },
            {
                name: 'varPrice',
                type: 'Number',
                value: this.selectedRental.price
            },
            {
                name: 'varAvailableAt',
                type: 'Date',
                value: this.selectedRental.availableAt
            }

        ];
    }




    handleSearch() {
        const priceRange = `${this.minPrice}-${this.maxPrice}`;

        fetchRentals({
            location: this.location,
            priceRange: priceRange,
            beds: this.beds,
            baths: this.baths,
            sortBy: this.sortBy
        })
            .then(result => {
                // Add firstPhotoUrl property to each rental object
                this.rentals = result.map(rental => ({
                    ...rental,
                    firstPhotoUrl: (rental.photoUrls && rental.photoUrls.length > 0) ? rental.photoUrls[0] : '',
                    secondPhotoUrl: (rental.photoUrls && rental.photoUrls.length > 1) ? rental.photoUrls[1] : '',
                    thirdPhotoUrl: (rental.photoUrls && rental.photoUrls.length > 2) ? rental.photoUrls[2] : '',
                    fourthPhotoUrl: (rental.photoUrls && rental.photoUrls.length > 3) ? rental.photoUrls[3] : ''
                }));
                this.closeFilterModal();
                console.log('Rentals:', this.rentals);
            })
            .catch(error => {
                console.error('Error fetching rentals:', error);
            });
    }

}