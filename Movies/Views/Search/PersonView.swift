//
//  PersonView.swift
//  Movies
//
//  Created by Anna Baidakova on 20/09/2025.
//

import SwiftUI

struct PersonView: View {
    @StateObject var viewModel: PersonViewModel
    
    init(id: Int) {
        _viewModel = StateObject(wrappedValue: PersonViewModel(id: id))
    }
    
    init(viewModel: PersonViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        ScrollView {
            if let person = viewModel.person {
                personDetailSection(person: person)
                
            } else {
                ProgressView()
            }
            knownForSection
            actingSection
        }
        .task {
            await viewModel.loadAllContent()
        }
        .navigationTitle(viewModel.person?.name ?? "")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    @ViewBuilder
    private func personDetailSection(person: PersonResponse) -> some View {
        HStack(alignment: .top, spacing: 16) {
            AsyncImage(url: person.profileURL) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 121, height: 168)
                } else {
                    ZStack {
                        Rectangle().fill(Color.gray.opacity(0.3))
                        Image(systemName: "person.fill").foregroundColor(.white)
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(person.name)
                    .font(.custom("OpenSans-SemiBold", size: 18))
                    .foregroundStyle(.prussianBlue)
                    .lineLimit(2)
                    .padding(.top, -10)
                
                Text(person.knownForDepartment)
                    .font(.custom("OpenSans-Light", size: 14))
                    .foregroundStyle(.prussianBlue)
                
                Text(person.biography)
                    .font(.custom("OpenSans-Regular", size: 14))
                    .foregroundStyle(.marengo)
                
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .frame(maxWidth: .infinity)
    }
    
    @ViewBuilder
    private var knownForSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Known For")
                .font(.custom("OpenSans-SemiBold", size: 18))
                .foregroundStyle(.prussianBlue)
            
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(alignment: .top, spacing: 12) {
                            ForEach(viewModel.knownForItems, id: \.id) { item in
                                NavigationLink(destination: DetailView(item: item)) {
                                    ListItemView(item: item)
                                }
                            }
                        }
                    }
        }
        .padding(.leading, 16)
        .frame(maxWidth: .infinity)
    }
    
    @ViewBuilder
    private var actingSection: some View {
        VStack(alignment: .leading) {
            Text("Acting")
                .font(.custom("OpenSans-SemiBold", size: 18))
                .foregroundStyle(.prussianBlue)
            
            LazyVStack(alignment: .leading, spacing: 12) {
                ForEach(viewModel.actingItems) { item in
                    ActingRowView(item: item)
                }
            }
        }
        .padding(.leading, 16)
        
    }
}

private struct ActingRowView: View {
    let item: ListItem
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack(spacing: 22) {
                imageSection
                
                VStack {
                    titleAndYearSection
                    roleSection
                }
                
                Spacer()
            }
            .frame(height: 52)
            
            Divider()
        }
    }
    
    @ViewBuilder
    private var imageSection: some View {
        AsyncImage(url: item.posterURL) { phase in
            if let image = phase.image {
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                Rectangle().fill(Color.gray.opacity(0.3))
            }
        }
        .padding(.leading, 16)
        .frame(width: 32, height: 48)
    }
    
    @ViewBuilder
    private var titleAndYearSection: some View {
        NavigationLink(destination: DetailView(item: item)) {
            VStack(alignment: .leading) {
                HStack(spacing: 0) {
                    Text(item.displayName)
                        .font(.custom("OpenSans-SemiBold", size: 14))
                        .foregroundColor(.prussianBlue)
                    
                    Text(" | \(item.yearText)")
                        .font(.custom("OpenSans-Regular", size: 14))
                        .foregroundStyle(.graniteGray)
                    
                    Spacer()
                }
            }
        }
    }
    
    @ViewBuilder
    private var roleSection: some View {
        HStack(spacing: 0) {
            Text("as ")
                .font(.custom("OpenSans-Regular", size: 14))
                .foregroundStyle(.graniteGray)
            
            Text(item.displayCharacter)
                .font(.custom("OpenSans-Regular", size: 14))
                .foregroundColor(.prussianBlue)
            
            Spacer()
        }
    }
}

#Preview {
    NavigationView {
        PersonView(viewModel: PersonViewModel.mock)
    }
}
